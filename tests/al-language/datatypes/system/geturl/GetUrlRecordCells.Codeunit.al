// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); Base Application objects (table 18, 37, 32, page 21, 22, 38, 516, report 101, codeunit 80, query 100,
// records "Customer", "Sales Line" and "Item Ledger Entry"); own objects: table, query and report 80540, pages 84800 to 84810, a page extension and codeunit 84800.
// Probe: al-runner issue 7586 (review of the pull request for the client types, 2026-12-19). GetUrl(Client, Company, ObjectType, Id, Record [, UseFilters])
// for every client type of the earlier cases (Default, Windows, Phone, Tablet, Desktop, SOAP, OData, ODataV4, Api), with a Record of four tables
// (Customer: key Code; Sales Line: key enum, Code, Integer; Item Ledger Entry: key Integer; an own table: key Code), the five 5-argument and
// 6-argument forms (UseFilters absent, false, true), against codeunit 80, query 100, table 18, page 21 and 22, report 101, the own objects, pages
// of every page type, with a temporary source table, a source table view, a page extension, no source table and an API page, a page over another table
// than the record's, and an id no object has (2147483647). The record has its key set and a filter on a field that is not in the key. The last
// codeunit compares the id of the Api address with the Company table's Id and SystemId.
// Facts: see the Expect lines; every text is the full address with host, port and instance masked. The address of a page with a Record carries the
// bookmark or filter of the record and the id of the page, whatever the page is; every other object type with a Record gives the empty text; the
// service client types give the empty text for every object and record. The Api address of an existing company ends in companies(<id>) with the
// company's Company.Id (the SystemId is the same value), in lower case without braces.
// CLAIM: In the cells measured here, System.GetUrl with a Record of four tables answers the full address with the bookmark or filter of the record and the id of the page for every page, the empty text for every other object type, the empty text for the service client types, and the Api address ends in the company's Company.Id.
// Session and data: measured in an en-US session on the CRONUS demo data; the cell GetUrl_Api_MyCompany_Id needs the company `My Company` that the BC sandbox database of the matrix has, and compares the Id of that company.
// Not measured: records of tables other than the four above, a Record with a filter on a key field, and UseFilters with a RecordRef or a view set through SetView.
// BC versions: 27, 28, 29

table 80540 "GU7586 RC Row"
{
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

page 84800 "GU7586 RC Card"
{
    PageType = Card;
    SourceTable = "GU7586 RC Row";
}

page 84801 "GU7586 RC List"
{
    PageType = List;
    SourceTable = "GU7586 RC Row";
}

page 84802 "GU7586 RC Worksheet"
{
    PageType = Worksheet;
    SourceTable = "GU7586 RC Row";
}

page 84803 "GU7586 RC Document"
{
    PageType = Document;
    SourceTable = "GU7586 RC Row";
}

page 84804 "GU7586 RC CardPart"
{
    PageType = CardPart;
    SourceTable = "GU7586 RC Row";
}

page 84805 "GU7586 RC ListPart"
{
    PageType = ListPart;
    SourceTable = "GU7586 RC Row";
}

page 84806 "GU7586 RC Temp"
{
    PageType = Card;
    SourceTable = "GU7586 RC Row";
    SourceTableTemporary = true;
}

page 84807 "GU7586 RC View"
{
    PageType = Card;
    SourceTable = "GU7586 RC Row";
    SourceTableView = where(Id = const('X'));
}

page 84808 "GU7586 RC Extended"
{
    PageType = Card;
    SourceTable = "GU7586 RC Row";
}

pageextension 84808 "GU7586 RC Extension" extends "GU7586 RC Extended"
{
}

page 84809 "GU7586 RC NoSource"
{
    PageType = Card;
}

page 84810 "GU7586 RC Api"
{
    PageType = API;
    APIPublisher = 'probe';
    APIGroup = 'probe';
    APIVersion = 'v1.0';
    EntityName = 'guUfRow';
    EntitySetName = 'guUfRows';
    SourceTable = "GU7586 RC Row";
    ODataKeyFields = SystemId;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field(id; Rec.Id) { }
            }
        }
    }
}

codeunit 84800 "GU7586 RC Row Code"
{
}

query 80540 "GU7586 RC Query"
{
    elements
    {
        dataitem(Row; "GU7586 RC Row")
        {
            column(Id; Id) { }
        }
    }
}

report 80540 "GU7586 RC Report"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "GU7586 RC Row") { }
    }
}

codeunit 84801 "GU7586 Record Cells"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Base(): Text
    var
        Full: Text;
        At: Integer;
    begin
        Full := GetUrl(ClientType::Web);
        At := StrPos(Full, '?');
        if At > 0 then
            Full := CopyStr(Full, 1, At - 1);
        exit(Full);
    end;

    local procedure Host(Value: Text): Text
    var
        At: Integer;
        Rest: Text;
        Slash: Integer;
        Q: Integer;
    begin
        At := StrPos(Value, '://');
        if At = 0 then
            exit(Value);
        Rest := CopyStr(Value, At + 3);
        Slash := StrPos(Rest, '/');
        if Slash = 0 then
            exit(CopyStr(Value, 1, At + 2) + '<host>');
        Rest := CopyStr(Rest, Slash + 1);
        Slash := StrPos(Rest + '/', '/');
        Q := StrPos(Rest + '?', '?');
        if Q < Slash then
            Slash := Q;
        exit(CopyStr(Value, 1, At + 2) + '<host>/<instance>' + CopyStr(Rest, Slash));
    end;

    local procedure Shape(Value: Text): Text
    var
        B: Text;
    begin
        B := Base();
        if B <> '' then
            Value := Value.Replace(B, '<base>');
        exit(Host(Value));
    end;

    [TryFunction]
    local procedure TryNone(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var Result: Text)
    begin
        Result := GetUrl(Client, Company, ObjType, ObjId);
    end;

    [TryFunction]
    local procedure TryCust(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var R: Record Customer; Mode: Integer; var Result: Text)
    begin
        case Mode of
            0: Result := GetUrl(Client, Company, ObjType, ObjId, R);
            1: Result := GetUrl(Client, Company, ObjType, ObjId, R, false);
            2: Result := GetUrl(Client, Company, ObjType, ObjId, R, true);
        end;
    end;

    [TryFunction]
    local procedure TrySales(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var R: Record "Sales Line"; Mode: Integer; var Result: Text)
    begin
        case Mode of
            0: Result := GetUrl(Client, Company, ObjType, ObjId, R);
            1: Result := GetUrl(Client, Company, ObjType, ObjId, R, false);
            2: Result := GetUrl(Client, Company, ObjType, ObjId, R, true);
        end;
    end;

    [TryFunction]
    local procedure TryIle(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var R: Record "Item Ledger Entry"; Mode: Integer; var Result: Text)
    begin
        case Mode of
            0: Result := GetUrl(Client, Company, ObjType, ObjId, R);
            1: Result := GetUrl(Client, Company, ObjType, ObjId, R, false);
            2: Result := GetUrl(Client, Company, ObjType, ObjId, R, true);
        end;
    end;

    [TryFunction]
    local procedure TryRow(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; var R: Record "GU7586 RC Row"; Mode: Integer; var Result: Text)
    begin
        case Mode of
            0: Result := GetUrl(Client, Company, ObjType, ObjId, R);
            1: Result := GetUrl(Client, Company, ObjType, ObjId, R, false);
            2: Result := GetUrl(Client, Company, ObjType, ObjId, R, true);
        end;
    end;

    // Rec: 0 none, 1 Customer, 2 Sales Line (key: enum, Code, Integer), 3 Item Ledger Entry (key: Integer), 4 the own table GU7586 RC Row (key: Code); Mode: 0 five arguments, 1 UseFilters false, 2 UseFilters true.
    local procedure Call(Client: ClientType; Company: Text; ObjType: ObjectType; ObjId: Integer; Rec: Integer; Mode: Integer): Text
    var
        Cust: Record Customer;
        Sales: Record "Sales Line";
        Ile: Record "Item Ledger Entry";
        Row: Record "GU7586 RC Row";
        R: Text;
        Done: Boolean;
    begin
        ClearLastError();
        case Rec of
            0:
                Done := TryNone(Client, Company, ObjType, ObjId, R);
            1:
                begin
                    Cust."No." := 'LT7586';
                    Cust.SetRange(Name, 'Alpha');
                    Done := TryCust(Client, Company, ObjType, ObjId, Cust, Mode, R);
                end;
            2:
                begin
                    Sales."Document Type" := Sales."Document Type"::Order;
                    Sales."Document No." := 'LT7586';
                    Sales."Line No." := 10000;
                    Sales.SetRange(Description, 'Alpha');
                    Done := TrySales(Client, Company, ObjType, ObjId, Sales, Mode, R);
                end;
            3:
                begin
                    Ile."Entry No." := 5;
                    Ile.SetRange(Description, 'Alpha');
                    Done := TryIle(Client, Company, ObjType, ObjId, Ile, Mode, R);
                end;
            4:
                begin
                    Row.Id := 'LT7586';
                    Row.SetRange(Name, 'Alpha');
                    Done := TryRow(Client, Company, ObjType, ObjId, Row, Mode, R);
                end;
        end;
        if Done then
            exit('ok|' + Shape(R));
        exit('error|' + GetLastErrorCode() + '|' + GetLastErrorText());
    end;

    local procedure Cell(var Observer: Codeunit "Probe Observer"; Client: ClientType; Name: Text; Company: Text; ObjType: ObjectType; ObjId: Integer; Rec: Integer; Mode: Integer)
    begin
        Observer.Observe(Name, Call(Client, Company, ObjType, ObjId, Rec, Mode));
    end;

    local procedure Two(var Observer: Codeunit "Probe Observer"; Client: ClientType; Name: Text; Company: Text; ObjType: ObjectType; ObjId: Integer; Rec: Integer)
    begin
        Cell(Observer, Client, Name + ' 5', Company, ObjType, ObjId, Rec, 0);
        Cell(Observer, Client, Name + ' T', Company, ObjType, ObjId, Rec, 2);
    end;

    local procedure Modes(var Observer: Codeunit "Probe Observer"; Client: ClientType; Name: Text; Company: Text; ObjType: ObjectType; ObjId: Integer; Rec: Integer)
    begin
        Cell(Observer, Client, Name + ' 5', Company, ObjType, ObjId, Rec, 0);
        Cell(Observer, Client, Name + ' F', Company, ObjType, ObjId, Rec, 1);
        Cell(Observer, Client, Name + ' T', Company, ObjType, ObjId, Rec, 2);
    end;


    [Test]
    procedure Default_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Default, 'default cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Default, 'default qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Default, 'default tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Default, 'default rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('default cu cust 5', 'ok|');
        Observer.Expect('default cu cust F', 'ok|');
        Observer.Expect('default cu cust T', 'ok|');
        Observer.Expect('default cu cust nocompany 5', 'ok|');
        Observer.Expect('default cu cust nocompany F', 'ok|');
        Observer.Expect('default cu cust nocompany T', 'ok|');
        Observer.Expect('default qy cust 5', 'ok|');
        Observer.Expect('default qy cust F', 'ok|');
        Observer.Expect('default qy cust T', 'ok|');
        Observer.Expect('default tb cust 5', 'ok|');
        Observer.Expect('default tb cust F', 'ok|');
        Observer.Expect('default tb cust T', 'ok|');
        Observer.Expect('default rp cust 5', 'ok|');
        Observer.Expect('default rp cust F', 'ok|');
        Observer.Expect('default rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('default pg SL own 516 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL own 516 F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL own 516 T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Default, 'default pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('default pg SL on card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on card F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg SL on custlist 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on custlist F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on custlist T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Default, 'default pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('default pg ILE own 38 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE own 38 F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE own 38 T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg ILE on card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE on card F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE on card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Default, 'default pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Default, 'default pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('default pg ILE on SL 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE on SL F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('default pg ILE on SL T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg SL on ILE 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on ILE F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('default pg SL on ILE T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg cust on SL 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg cust on SL F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg cust on SL T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Default, 'default tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Default, 'default cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Default, 'default rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Default, 'default qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('default tb SL own 5', 'ok|');
        Observer.Expect('default tb SL own F', 'ok|');
        Observer.Expect('default tb SL own T', 'ok|');
        Observer.Expect('default tb SL on cust 5', 'ok|');
        Observer.Expect('default tb SL on cust F', 'ok|');
        Observer.Expect('default tb SL on cust T', 'ok|');
        Observer.Expect('default cu SL 5', 'ok|');
        Observer.Expect('default cu SL F', 'ok|');
        Observer.Expect('default cu SL T', 'ok|');
        Observer.Expect('default rp SL 5', 'ok|');
        Observer.Expect('default rp SL F', 'ok|');
        Observer.Expect('default rp SL T', 'ok|');
        Observer.Expect('default qy SL 5', 'ok|');
        Observer.Expect('default qy SL F', 'ok|');
        Observer.Expect('default qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Default, 'default tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Default, 'default tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Default, 'default cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Default, 'default rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Default, 'default qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('default tb ILE own 5', 'ok|');
        Observer.Expect('default tb ILE own F', 'ok|');
        Observer.Expect('default tb ILE own T', 'ok|');
        Observer.Expect('default tb ILE on SL 5', 'ok|');
        Observer.Expect('default tb ILE on SL F', 'ok|');
        Observer.Expect('default tb ILE on SL T', 'ok|');
        Observer.Expect('default cu ILE 5', 'ok|');
        Observer.Expect('default cu ILE F', 'ok|');
        Observer.Expect('default cu ILE T', 'ok|');
        Observer.Expect('default rp ILE 5', 'ok|');
        Observer.Expect('default rp ILE F', 'ok|');
        Observer.Expect('default rp ILE T', 'ok|');
        Observer.Expect('default qy ILE 5', 'ok|');
        Observer.Expect('default qy ILE F', 'ok|');
        Observer.Expect('default qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Default, 'default pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Default, 'default pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Default, 'default pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Default, 'default pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('default pg row card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row list 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84801&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row list T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84801&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row worksheet 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84802&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row worksheet T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84802&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row document 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84803&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row document T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84803&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Default, 'default pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Default, 'default pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Default, 'default pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Default, 'default pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('default pg row cardpart 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84804&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row cardpart T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84804&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row listpart 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84805&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row listpart T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84805&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row temp 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84806&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row temp T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84806&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row view 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84807&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row view T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84807&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Default, 'default pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Default, 'default pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Default, 'default pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Default, 'default tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Default, 'default cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('default pg row extended 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84808&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row extended T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84808&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row nosource 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84809&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row nosource T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84809&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default pg row api 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84810&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg row api T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84810&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default tb row own 5', 'ok|');
        Observer.Expect('default tb row own T', 'ok|');
        Observer.Expect('default cu row own 5', 'ok|');
        Observer.Expect('default cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Default, 'default own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Default, 'default own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Default, 'default own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Default, 'default own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Default, 'default own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Default, 'default own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Default, 'default own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('default own cu none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=84800');
        Observer.Expect('default own qy none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=80540');
        Observer.Expect('default own tb none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=80540');
        Observer.Expect('default own rp none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=80540');
        Observer.Expect('default own pg none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800');
        Observer.Expect('default own qy row 5', 'ok|');
        Observer.Expect('default own qy row T', 'ok|');
        Observer.Expect('default own rp row 5', 'ok|');
        Observer.Expect('default own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Default_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Default, 'default cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Default, 'default qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Default, 'default tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Default, 'default pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Default, 'default rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Default, 'default cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Default, 'default qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Default, 'default tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Default, 'default pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Default, 'default rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('default cu missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=2147483647');
        Observer.Expect('default qy missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=2147483647');
        Observer.Expect('default tb missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=2147483647');
        Observer.Expect('default pg missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647');
        Observer.Expect('default rp missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=2147483647');
        Observer.Expect('default cu missing cust 5', 'ok|');
        Observer.Expect('default cu missing cust F', 'ok|');
        Observer.Expect('default cu missing cust T', 'ok|');
        Observer.Expect('default qy missing cust 5', 'ok|');
        Observer.Expect('default qy missing cust F', 'ok|');
        Observer.Expect('default qy missing cust T', 'ok|');
        Observer.Expect('default tb missing cust 5', 'ok|');
        Observer.Expect('default tb missing cust F', 'ok|');
        Observer.Expect('default tb missing cust T', 'ok|');
        Observer.Expect('default pg missing cust 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg missing cust F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('default pg missing cust T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('default rp missing cust 5', 'ok|');
        Observer.Expect('default rp missing cust F', 'ok|');
        Observer.Expect('default rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Windows, 'windows cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Windows, 'windows qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Windows, 'windows tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Windows, 'windows rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('windows cu cust 5', 'ok|');
        Observer.Expect('windows cu cust F', 'ok|');
        Observer.Expect('windows cu cust T', 'ok|');
        Observer.Expect('windows cu cust nocompany 5', 'ok|');
        Observer.Expect('windows cu cust nocompany F', 'ok|');
        Observer.Expect('windows cu cust nocompany T', 'ok|');
        Observer.Expect('windows qy cust 5', 'ok|');
        Observer.Expect('windows qy cust F', 'ok|');
        Observer.Expect('windows qy cust T', 'ok|');
        Observer.Expect('windows tb cust 5', 'ok|');
        Observer.Expect('windows tb cust F', 'ok|');
        Observer.Expect('windows tb cust T', 'ok|');
        Observer.Expect('windows rp cust 5', 'ok|');
        Observer.Expect('windows rp cust F', 'ok|');
        Observer.Expect('windows rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('windows pg SL own 516 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL own 516 F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL own 516 T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Windows, 'windows pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('windows pg SL on card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on card F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg SL on custlist 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on custlist F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on custlist T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=22&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Windows, 'windows pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('windows pg ILE own 38 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE own 38 F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE own 38 T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg ILE on card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE on card F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE on card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=21&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Windows, 'windows pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Windows, 'windows pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('windows pg ILE on SL 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE on SL F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('windows pg ILE on SL T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg SL on ILE 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on ILE F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('windows pg SL on ILE T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=38&$filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg cust on SL 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg cust on SL F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg cust on SL T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=516&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Windows, 'windows tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Windows, 'windows cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Windows, 'windows rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Windows, 'windows qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('windows tb SL own 5', 'ok|');
        Observer.Expect('windows tb SL own F', 'ok|');
        Observer.Expect('windows tb SL own T', 'ok|');
        Observer.Expect('windows tb SL on cust 5', 'ok|');
        Observer.Expect('windows tb SL on cust F', 'ok|');
        Observer.Expect('windows tb SL on cust T', 'ok|');
        Observer.Expect('windows cu SL 5', 'ok|');
        Observer.Expect('windows cu SL F', 'ok|');
        Observer.Expect('windows cu SL T', 'ok|');
        Observer.Expect('windows rp SL 5', 'ok|');
        Observer.Expect('windows rp SL F', 'ok|');
        Observer.Expect('windows rp SL T', 'ok|');
        Observer.Expect('windows qy SL 5', 'ok|');
        Observer.Expect('windows qy SL F', 'ok|');
        Observer.Expect('windows qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Windows, 'windows tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Windows, 'windows tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Windows, 'windows cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Windows, 'windows rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Windows, 'windows qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('windows tb ILE own 5', 'ok|');
        Observer.Expect('windows tb ILE own F', 'ok|');
        Observer.Expect('windows tb ILE own T', 'ok|');
        Observer.Expect('windows tb ILE on SL 5', 'ok|');
        Observer.Expect('windows tb ILE on SL F', 'ok|');
        Observer.Expect('windows tb ILE on SL T', 'ok|');
        Observer.Expect('windows cu ILE 5', 'ok|');
        Observer.Expect('windows cu ILE F', 'ok|');
        Observer.Expect('windows cu ILE T', 'ok|');
        Observer.Expect('windows rp ILE 5', 'ok|');
        Observer.Expect('windows rp ILE F', 'ok|');
        Observer.Expect('windows rp ILE T', 'ok|');
        Observer.Expect('windows qy ILE 5', 'ok|');
        Observer.Expect('windows qy ILE F', 'ok|');
        Observer.Expect('windows qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Windows, 'windows pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Windows, 'windows pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Windows, 'windows pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Windows, 'windows pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('windows pg row card 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row card T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row list 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84801&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row list T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84801&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row worksheet 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84802&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row worksheet T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84802&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row document 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84803&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row document T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84803&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Windows, 'windows pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Windows, 'windows pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Windows, 'windows pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Windows, 'windows pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('windows pg row cardpart 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84804&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row cardpart T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84804&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row listpart 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84805&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row listpart T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84805&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row temp 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84806&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row temp T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84806&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row view 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84807&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row view T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84807&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Windows, 'windows pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Windows, 'windows pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Windows, 'windows pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Windows, 'windows tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Windows, 'windows cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('windows pg row extended 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84808&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row extended T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84808&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row nosource 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84809&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row nosource T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84809&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows pg row api 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84810&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg row api T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84810&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows tb row own 5', 'ok|');
        Observer.Expect('windows tb row own T', 'ok|');
        Observer.Expect('windows cu row own 5', 'ok|');
        Observer.Expect('windows cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Windows, 'windows own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Windows, 'windows own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Windows, 'windows own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Windows, 'windows own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Windows, 'windows own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Windows, 'windows own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Windows, 'windows own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('windows own cu none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=84800');
        Observer.Expect('windows own qy none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=80540');
        Observer.Expect('windows own tb none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=80540');
        Observer.Expect('windows own rp none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=80540');
        Observer.Expect('windows own pg none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=84800');
        Observer.Expect('windows own qy row 5', 'ok|');
        Observer.Expect('windows own qy row T', 'ok|');
        Observer.Expect('windows own rp row 5', 'ok|');
        Observer.Expect('windows own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Windows_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Windows, 'windows cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Windows, 'windows qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Windows, 'windows tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Windows, 'windows pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Windows, 'windows rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Windows, 'windows cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Windows, 'windows qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Windows, 'windows tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Windows, 'windows pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Windows, 'windows rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('windows cu missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runcodeunit?codeunit=2147483647');
        Observer.Expect('windows qy missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runquery?query=2147483647');
        Observer.Expect('windows tb missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runtable?table=2147483647');
        Observer.Expect('windows pg missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647');
        Observer.Expect('windows rp missing none', 'ok|dynamicsnav://<host>/<instance>/<Company>/runreport?report=2147483647');
        Observer.Expect('windows cu missing cust 5', 'ok|');
        Observer.Expect('windows cu missing cust F', 'ok|');
        Observer.Expect('windows cu missing cust T', 'ok|');
        Observer.Expect('windows qy missing cust 5', 'ok|');
        Observer.Expect('windows qy missing cust F', 'ok|');
        Observer.Expect('windows qy missing cust T', 'ok|');
        Observer.Expect('windows tb missing cust 5', 'ok|');
        Observer.Expect('windows tb missing cust F', 'ok|');
        Observer.Expect('windows tb missing cust T', 'ok|');
        Observer.Expect('windows pg missing cust 5', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg missing cust F', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('windows pg missing cust T', 'ok|dynamicsnav://<host>/<instance>/<Company>/runpage?page=2147483647&$filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('windows rp missing cust 5', 'ok|');
        Observer.Expect('windows rp missing cust F', 'ok|');
        Observer.Expect('windows rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Phone, 'phone cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Phone, 'phone qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Phone, 'phone tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Phone, 'phone rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('phone cu cust 5', 'ok|');
        Observer.Expect('phone cu cust F', 'ok|');
        Observer.Expect('phone cu cust T', 'ok|');
        Observer.Expect('phone cu cust nocompany 5', 'ok|');
        Observer.Expect('phone cu cust nocompany F', 'ok|');
        Observer.Expect('phone cu cust nocompany T', 'ok|');
        Observer.Expect('phone qy cust 5', 'ok|');
        Observer.Expect('phone qy cust F', 'ok|');
        Observer.Expect('phone qy cust T', 'ok|');
        Observer.Expect('phone tb cust 5', 'ok|');
        Observer.Expect('phone tb cust F', 'ok|');
        Observer.Expect('phone tb cust T', 'ok|');
        Observer.Expect('phone rp cust 5', 'ok|');
        Observer.Expect('phone rp cust F', 'ok|');
        Observer.Expect('phone rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('phone pg SL own 516 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL own 516 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL own 516 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Phone, 'phone pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('phone pg SL on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg SL on custlist 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on custlist F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on custlist T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Phone, 'phone pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('phone pg ILE own 38 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE own 38 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE own 38 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg ILE on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Phone, 'phone pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Phone, 'phone pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('phone pg ILE on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('phone pg ILE on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg SL on ILE 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on ILE F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('phone pg SL on ILE T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg cust on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg cust on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg cust on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Phone, 'phone tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Phone, 'phone cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Phone, 'phone rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Phone, 'phone qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('phone tb SL own 5', 'ok|');
        Observer.Expect('phone tb SL own F', 'ok|');
        Observer.Expect('phone tb SL own T', 'ok|');
        Observer.Expect('phone tb SL on cust 5', 'ok|');
        Observer.Expect('phone tb SL on cust F', 'ok|');
        Observer.Expect('phone tb SL on cust T', 'ok|');
        Observer.Expect('phone cu SL 5', 'ok|');
        Observer.Expect('phone cu SL F', 'ok|');
        Observer.Expect('phone cu SL T', 'ok|');
        Observer.Expect('phone rp SL 5', 'ok|');
        Observer.Expect('phone rp SL F', 'ok|');
        Observer.Expect('phone rp SL T', 'ok|');
        Observer.Expect('phone qy SL 5', 'ok|');
        Observer.Expect('phone qy SL F', 'ok|');
        Observer.Expect('phone qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Phone, 'phone tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Phone, 'phone tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Phone, 'phone cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Phone, 'phone rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Phone, 'phone qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('phone tb ILE own 5', 'ok|');
        Observer.Expect('phone tb ILE own F', 'ok|');
        Observer.Expect('phone tb ILE own T', 'ok|');
        Observer.Expect('phone tb ILE on SL 5', 'ok|');
        Observer.Expect('phone tb ILE on SL F', 'ok|');
        Observer.Expect('phone tb ILE on SL T', 'ok|');
        Observer.Expect('phone cu ILE 5', 'ok|');
        Observer.Expect('phone cu ILE F', 'ok|');
        Observer.Expect('phone cu ILE T', 'ok|');
        Observer.Expect('phone rp ILE 5', 'ok|');
        Observer.Expect('phone rp ILE F', 'ok|');
        Observer.Expect('phone rp ILE T', 'ok|');
        Observer.Expect('phone qy ILE 5', 'ok|');
        Observer.Expect('phone qy ILE F', 'ok|');
        Observer.Expect('phone qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Phone, 'phone pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Phone, 'phone pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Phone, 'phone pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Phone, 'phone pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('phone pg row card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row list 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row list T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row worksheet 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row worksheet T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row document 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row document T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Phone, 'phone pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Phone, 'phone pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Phone, 'phone pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Phone, 'phone pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('phone pg row cardpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row cardpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row listpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row listpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row temp 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row temp T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row view 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row view T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Phone, 'phone pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Phone, 'phone pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Phone, 'phone pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Phone, 'phone tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Phone, 'phone cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('phone pg row extended 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row extended T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row nosource 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row nosource T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone pg row api 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg row api T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone tb row own 5', 'ok|');
        Observer.Expect('phone tb row own T', 'ok|');
        Observer.Expect('phone cu row own 5', 'ok|');
        Observer.Expect('phone cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Phone, 'phone own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Phone, 'phone own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Phone, 'phone own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Phone, 'phone own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Phone, 'phone own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Phone, 'phone own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Phone, 'phone own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('phone own cu none', 'ok|');
        Observer.Expect('phone own qy none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=80540');
        Observer.Expect('phone own tb none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=80540');
        Observer.Expect('phone own rp none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=80540');
        Observer.Expect('phone own pg none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800');
        Observer.Expect('phone own qy row 5', 'ok|');
        Observer.Expect('phone own qy row T', 'ok|');
        Observer.Expect('phone own rp row 5', 'ok|');
        Observer.Expect('phone own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Phone_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Phone, 'phone cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Phone, 'phone qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Phone, 'phone tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Phone, 'phone pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Phone, 'phone rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Phone, 'phone cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Phone, 'phone qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Phone, 'phone tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Phone, 'phone pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Phone, 'phone rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('phone cu missing none', 'ok|');
        Observer.Expect('phone qy missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('phone tb missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Expect('phone pg missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647');
        Observer.Expect('phone rp missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=2147483647');
        Observer.Expect('phone cu missing cust 5', 'ok|');
        Observer.Expect('phone cu missing cust F', 'ok|');
        Observer.Expect('phone cu missing cust T', 'ok|');
        Observer.Expect('phone qy missing cust 5', 'ok|');
        Observer.Expect('phone qy missing cust F', 'ok|');
        Observer.Expect('phone qy missing cust T', 'ok|');
        Observer.Expect('phone tb missing cust 5', 'ok|');
        Observer.Expect('phone tb missing cust F', 'ok|');
        Observer.Expect('phone tb missing cust T', 'ok|');
        Observer.Expect('phone pg missing cust 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg missing cust F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('phone pg missing cust T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('phone rp missing cust 5', 'ok|');
        Observer.Expect('phone rp missing cust F', 'ok|');
        Observer.Expect('phone rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Tablet, 'tablet cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Tablet, 'tablet qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Tablet, 'tablet tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Tablet, 'tablet rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('tablet cu cust 5', 'ok|');
        Observer.Expect('tablet cu cust F', 'ok|');
        Observer.Expect('tablet cu cust T', 'ok|');
        Observer.Expect('tablet cu cust nocompany 5', 'ok|');
        Observer.Expect('tablet cu cust nocompany F', 'ok|');
        Observer.Expect('tablet cu cust nocompany T', 'ok|');
        Observer.Expect('tablet qy cust 5', 'ok|');
        Observer.Expect('tablet qy cust F', 'ok|');
        Observer.Expect('tablet qy cust T', 'ok|');
        Observer.Expect('tablet tb cust 5', 'ok|');
        Observer.Expect('tablet tb cust F', 'ok|');
        Observer.Expect('tablet tb cust T', 'ok|');
        Observer.Expect('tablet rp cust 5', 'ok|');
        Observer.Expect('tablet rp cust F', 'ok|');
        Observer.Expect('tablet rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('tablet pg SL own 516 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL own 516 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL own 516 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Tablet, 'tablet pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('tablet pg SL on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg SL on custlist 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on custlist F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on custlist T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Tablet, 'tablet pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('tablet pg ILE own 38 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE own 38 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE own 38 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg ILE on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Tablet, 'tablet pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Tablet, 'tablet pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('tablet pg ILE on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('tablet pg ILE on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg SL on ILE 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on ILE F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('tablet pg SL on ILE T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg cust on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg cust on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg cust on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Tablet, 'tablet tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Tablet, 'tablet cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Tablet, 'tablet rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Tablet, 'tablet qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('tablet tb SL own 5', 'ok|');
        Observer.Expect('tablet tb SL own F', 'ok|');
        Observer.Expect('tablet tb SL own T', 'ok|');
        Observer.Expect('tablet tb SL on cust 5', 'ok|');
        Observer.Expect('tablet tb SL on cust F', 'ok|');
        Observer.Expect('tablet tb SL on cust T', 'ok|');
        Observer.Expect('tablet cu SL 5', 'ok|');
        Observer.Expect('tablet cu SL F', 'ok|');
        Observer.Expect('tablet cu SL T', 'ok|');
        Observer.Expect('tablet rp SL 5', 'ok|');
        Observer.Expect('tablet rp SL F', 'ok|');
        Observer.Expect('tablet rp SL T', 'ok|');
        Observer.Expect('tablet qy SL 5', 'ok|');
        Observer.Expect('tablet qy SL F', 'ok|');
        Observer.Expect('tablet qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Tablet, 'tablet tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Tablet, 'tablet tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Tablet, 'tablet cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Tablet, 'tablet rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Tablet, 'tablet qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('tablet tb ILE own 5', 'ok|');
        Observer.Expect('tablet tb ILE own F', 'ok|');
        Observer.Expect('tablet tb ILE own T', 'ok|');
        Observer.Expect('tablet tb ILE on SL 5', 'ok|');
        Observer.Expect('tablet tb ILE on SL F', 'ok|');
        Observer.Expect('tablet tb ILE on SL T', 'ok|');
        Observer.Expect('tablet cu ILE 5', 'ok|');
        Observer.Expect('tablet cu ILE F', 'ok|');
        Observer.Expect('tablet cu ILE T', 'ok|');
        Observer.Expect('tablet rp ILE 5', 'ok|');
        Observer.Expect('tablet rp ILE F', 'ok|');
        Observer.Expect('tablet rp ILE T', 'ok|');
        Observer.Expect('tablet qy ILE 5', 'ok|');
        Observer.Expect('tablet qy ILE F', 'ok|');
        Observer.Expect('tablet qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Tablet, 'tablet pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('tablet pg row card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row list 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row list T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row worksheet 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row worksheet T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row document 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row document T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Tablet, 'tablet pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('tablet pg row cardpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row cardpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row listpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row listpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row temp 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row temp T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row view 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row view T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Tablet, 'tablet pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Tablet, 'tablet pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Tablet, 'tablet tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Tablet, 'tablet cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('tablet pg row extended 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row extended T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row nosource 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row nosource T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet pg row api 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg row api T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet tb row own 5', 'ok|');
        Observer.Expect('tablet tb row own T', 'ok|');
        Observer.Expect('tablet cu row own 5', 'ok|');
        Observer.Expect('tablet cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Tablet, 'tablet own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Tablet, 'tablet own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Tablet, 'tablet own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('tablet own cu none', 'ok|');
        Observer.Expect('tablet own qy none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=80540');
        Observer.Expect('tablet own tb none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=80540');
        Observer.Expect('tablet own rp none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=80540');
        Observer.Expect('tablet own pg none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800');
        Observer.Expect('tablet own qy row 5', 'ok|');
        Observer.Expect('tablet own qy row T', 'ok|');
        Observer.Expect('tablet own rp row 5', 'ok|');
        Observer.Expect('tablet own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Tablet_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Tablet, 'tablet cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Tablet, 'tablet rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Tablet, 'tablet cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Tablet, 'tablet qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Tablet, 'tablet tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Tablet, 'tablet pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Tablet, 'tablet rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('tablet cu missing none', 'ok|');
        Observer.Expect('tablet qy missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('tablet tb missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Expect('tablet pg missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647');
        Observer.Expect('tablet rp missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=2147483647');
        Observer.Expect('tablet cu missing cust 5', 'ok|');
        Observer.Expect('tablet cu missing cust F', 'ok|');
        Observer.Expect('tablet cu missing cust T', 'ok|');
        Observer.Expect('tablet qy missing cust 5', 'ok|');
        Observer.Expect('tablet qy missing cust F', 'ok|');
        Observer.Expect('tablet qy missing cust T', 'ok|');
        Observer.Expect('tablet tb missing cust 5', 'ok|');
        Observer.Expect('tablet tb missing cust F', 'ok|');
        Observer.Expect('tablet tb missing cust T', 'ok|');
        Observer.Expect('tablet pg missing cust 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg missing cust F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('tablet pg missing cust T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('tablet rp missing cust 5', 'ok|');
        Observer.Expect('tablet rp missing cust F', 'ok|');
        Observer.Expect('tablet rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Desktop, 'desktop cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Desktop, 'desktop qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Desktop, 'desktop tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Desktop, 'desktop rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('desktop cu cust 5', 'ok|');
        Observer.Expect('desktop cu cust F', 'ok|');
        Observer.Expect('desktop cu cust T', 'ok|');
        Observer.Expect('desktop cu cust nocompany 5', 'ok|');
        Observer.Expect('desktop cu cust nocompany F', 'ok|');
        Observer.Expect('desktop cu cust nocompany T', 'ok|');
        Observer.Expect('desktop qy cust 5', 'ok|');
        Observer.Expect('desktop qy cust F', 'ok|');
        Observer.Expect('desktop qy cust T', 'ok|');
        Observer.Expect('desktop tb cust 5', 'ok|');
        Observer.Expect('desktop tb cust F', 'ok|');
        Observer.Expect('desktop tb cust T', 'ok|');
        Observer.Expect('desktop rp cust 5', 'ok|');
        Observer.Expect('desktop rp cust F', 'ok|');
        Observer.Expect('desktop rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('desktop pg SL own 516 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL own 516 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL own 516 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Desktop, 'desktop pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('desktop pg SL on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg SL on custlist 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on custlist F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on custlist T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=22&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Desktop, 'desktop pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('desktop pg ILE own 38 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE own 38 F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE own 38 T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg ILE on card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE on card F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE on card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=21&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Desktop, 'desktop pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Desktop, 'desktop pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('desktop pg ILE on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=12%3bIAAAAACHBQ%3d%3d');
        Observer.Expect('desktop pg ILE on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg SL on ILE 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on ILE F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&bookmark=35%3bJQAAAACLAQAAAAJ7%2f0wAVAA3ADUAOAA2AAAAAIcQJw%3d%3d');
        Observer.Expect('desktop pg SL on ILE T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=38&filter=%27Description%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg cust on SL 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg cust on SL F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg cust on SL T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=516&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Desktop, 'desktop tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Desktop, 'desktop cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Desktop, 'desktop rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Desktop, 'desktop qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('desktop tb SL own 5', 'ok|');
        Observer.Expect('desktop tb SL own F', 'ok|');
        Observer.Expect('desktop tb SL own T', 'ok|');
        Observer.Expect('desktop tb SL on cust 5', 'ok|');
        Observer.Expect('desktop tb SL on cust F', 'ok|');
        Observer.Expect('desktop tb SL on cust T', 'ok|');
        Observer.Expect('desktop cu SL 5', 'ok|');
        Observer.Expect('desktop cu SL F', 'ok|');
        Observer.Expect('desktop cu SL T', 'ok|');
        Observer.Expect('desktop rp SL 5', 'ok|');
        Observer.Expect('desktop rp SL F', 'ok|');
        Observer.Expect('desktop rp SL T', 'ok|');
        Observer.Expect('desktop qy SL 5', 'ok|');
        Observer.Expect('desktop qy SL F', 'ok|');
        Observer.Expect('desktop qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Desktop, 'desktop tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Desktop, 'desktop tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Desktop, 'desktop cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Desktop, 'desktop rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Desktop, 'desktop qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('desktop tb ILE own 5', 'ok|');
        Observer.Expect('desktop tb ILE own F', 'ok|');
        Observer.Expect('desktop tb ILE own T', 'ok|');
        Observer.Expect('desktop tb ILE on SL 5', 'ok|');
        Observer.Expect('desktop tb ILE on SL F', 'ok|');
        Observer.Expect('desktop tb ILE on SL T', 'ok|');
        Observer.Expect('desktop cu ILE 5', 'ok|');
        Observer.Expect('desktop cu ILE F', 'ok|');
        Observer.Expect('desktop cu ILE T', 'ok|');
        Observer.Expect('desktop rp ILE 5', 'ok|');
        Observer.Expect('desktop rp ILE F', 'ok|');
        Observer.Expect('desktop rp ILE T', 'ok|');
        Observer.Expect('desktop qy ILE 5', 'ok|');
        Observer.Expect('desktop qy ILE F', 'ok|');
        Observer.Expect('desktop qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Desktop, 'desktop pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('desktop pg row card 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row card T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row list 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row list T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84801&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row worksheet 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row worksheet T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84802&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row document 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row document T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84803&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Desktop, 'desktop pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('desktop pg row cardpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row cardpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84804&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row listpart 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row listpart T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84805&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row temp 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row temp T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84806&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row view 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row view T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84807&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Desktop, 'desktop pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Desktop, 'desktop pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Desktop, 'desktop tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Desktop, 'desktop cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('desktop pg row extended 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row extended T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84808&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row nosource 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row nosource T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84809&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop pg row api 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&bookmark=23%3bnDoBAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg row api T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84810&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop tb row own 5', 'ok|');
        Observer.Expect('desktop tb row own T', 'ok|');
        Observer.Expect('desktop cu row own 5', 'ok|');
        Observer.Expect('desktop cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Desktop, 'desktop own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Desktop, 'desktop own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Desktop, 'desktop own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('desktop own cu none', 'ok|');
        Observer.Expect('desktop own qy none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=80540');
        Observer.Expect('desktop own tb none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=80540');
        Observer.Expect('desktop own rp none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=80540');
        Observer.Expect('desktop own pg none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=84800');
        Observer.Expect('desktop own qy row 5', 'ok|');
        Observer.Expect('desktop own qy row T', 'ok|');
        Observer.Expect('desktop own rp row 5', 'ok|');
        Observer.Expect('desktop own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Desktop_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Desktop, 'desktop cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Desktop, 'desktop rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Desktop, 'desktop cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Desktop, 'desktop qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Desktop, 'desktop tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Desktop, 'desktop pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Desktop, 'desktop rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('desktop cu missing none', 'ok|');
        Observer.Expect('desktop qy missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&query=2147483647');
        Observer.Expect('desktop tb missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&table=2147483647');
        Observer.Expect('desktop pg missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647');
        Observer.Expect('desktop rp missing none', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&report=2147483647');
        Observer.Expect('desktop cu missing cust 5', 'ok|');
        Observer.Expect('desktop cu missing cust F', 'ok|');
        Observer.Expect('desktop cu missing cust T', 'ok|');
        Observer.Expect('desktop qy missing cust 5', 'ok|');
        Observer.Expect('desktop qy missing cust F', 'ok|');
        Observer.Expect('desktop qy missing cust T', 'ok|');
        Observer.Expect('desktop tb missing cust 5', 'ok|');
        Observer.Expect('desktop tb missing cust F', 'ok|');
        Observer.Expect('desktop tb missing cust T', 'ok|');
        Observer.Expect('desktop pg missing cust 5', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg missing cust F', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&bookmark=23%3bEgAAAAJ7%2f0wAVAA3ADUAOAA2');
        Observer.Expect('desktop pg missing cust T', 'ok|ms-dynamicsnav://<host>/<instance>?company=<Company>&page=2147483647&filter=%27Name%27%20IS%20%27Alpha%27');
        Observer.Expect('desktop rp missing cust 5', 'ok|');
        Observer.Expect('desktop rp missing cust F', 'ok|');
        Observer.Expect('desktop rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::SOAP, 'soap cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::SOAP, 'soap qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::SOAP, 'soap tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::SOAP, 'soap rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('soap cu cust 5', 'ok|');
        Observer.Expect('soap cu cust F', 'ok|');
        Observer.Expect('soap cu cust T', 'ok|');
        Observer.Expect('soap cu cust nocompany 5', 'ok|');
        Observer.Expect('soap cu cust nocompany F', 'ok|');
        Observer.Expect('soap cu cust nocompany T', 'ok|');
        Observer.Expect('soap qy cust 5', 'ok|');
        Observer.Expect('soap qy cust F', 'ok|');
        Observer.Expect('soap qy cust T', 'ok|');
        Observer.Expect('soap tb cust 5', 'ok|');
        Observer.Expect('soap tb cust F', 'ok|');
        Observer.Expect('soap tb cust T', 'ok|');
        Observer.Expect('soap rp cust 5', 'ok|');
        Observer.Expect('soap rp cust F', 'ok|');
        Observer.Expect('soap rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('soap pg SL own 516 5', 'ok|');
        Observer.Expect('soap pg SL own 516 F', 'ok|');
        Observer.Expect('soap pg SL own 516 T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::SOAP, 'soap pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('soap pg SL on card 5', 'ok|');
        Observer.Expect('soap pg SL on card F', 'ok|');
        Observer.Expect('soap pg SL on card T', 'ok|');
        Observer.Expect('soap pg SL on custlist 5', 'ok|');
        Observer.Expect('soap pg SL on custlist F', 'ok|');
        Observer.Expect('soap pg SL on custlist T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::SOAP, 'soap pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('soap pg ILE own 38 5', 'ok|');
        Observer.Expect('soap pg ILE own 38 F', 'ok|');
        Observer.Expect('soap pg ILE own 38 T', 'ok|');
        Observer.Expect('soap pg ILE on card 5', 'ok|');
        Observer.Expect('soap pg ILE on card F', 'ok|');
        Observer.Expect('soap pg ILE on card T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::SOAP, 'soap pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::SOAP, 'soap pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('soap pg ILE on SL 5', 'ok|');
        Observer.Expect('soap pg ILE on SL F', 'ok|');
        Observer.Expect('soap pg ILE on SL T', 'ok|');
        Observer.Expect('soap pg SL on ILE 5', 'ok|');
        Observer.Expect('soap pg SL on ILE F', 'ok|');
        Observer.Expect('soap pg SL on ILE T', 'ok|');
        Observer.Expect('soap pg cust on SL 5', 'ok|');
        Observer.Expect('soap pg cust on SL F', 'ok|');
        Observer.Expect('soap pg cust on SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::SOAP, 'soap tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::SOAP, 'soap cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::SOAP, 'soap rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::SOAP, 'soap qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('soap tb SL own 5', 'ok|');
        Observer.Expect('soap tb SL own F', 'ok|');
        Observer.Expect('soap tb SL own T', 'ok|');
        Observer.Expect('soap tb SL on cust 5', 'ok|');
        Observer.Expect('soap tb SL on cust F', 'ok|');
        Observer.Expect('soap tb SL on cust T', 'ok|');
        Observer.Expect('soap cu SL 5', 'ok|');
        Observer.Expect('soap cu SL F', 'ok|');
        Observer.Expect('soap cu SL T', 'ok|');
        Observer.Expect('soap rp SL 5', 'ok|');
        Observer.Expect('soap rp SL F', 'ok|');
        Observer.Expect('soap rp SL T', 'ok|');
        Observer.Expect('soap qy SL 5', 'ok|');
        Observer.Expect('soap qy SL F', 'ok|');
        Observer.Expect('soap qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::SOAP, 'soap tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::SOAP, 'soap tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::SOAP, 'soap cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::SOAP, 'soap rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::SOAP, 'soap qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('soap tb ILE own 5', 'ok|');
        Observer.Expect('soap tb ILE own F', 'ok|');
        Observer.Expect('soap tb ILE own T', 'ok|');
        Observer.Expect('soap tb ILE on SL 5', 'ok|');
        Observer.Expect('soap tb ILE on SL F', 'ok|');
        Observer.Expect('soap tb ILE on SL T', 'ok|');
        Observer.Expect('soap cu ILE 5', 'ok|');
        Observer.Expect('soap cu ILE F', 'ok|');
        Observer.Expect('soap cu ILE T', 'ok|');
        Observer.Expect('soap rp ILE 5', 'ok|');
        Observer.Expect('soap rp ILE F', 'ok|');
        Observer.Expect('soap rp ILE T', 'ok|');
        Observer.Expect('soap qy ILE 5', 'ok|');
        Observer.Expect('soap qy ILE F', 'ok|');
        Observer.Expect('soap qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::SOAP, 'soap pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('soap pg row card 5', 'ok|');
        Observer.Expect('soap pg row card T', 'ok|');
        Observer.Expect('soap pg row list 5', 'ok|');
        Observer.Expect('soap pg row list T', 'ok|');
        Observer.Expect('soap pg row worksheet 5', 'ok|');
        Observer.Expect('soap pg row worksheet T', 'ok|');
        Observer.Expect('soap pg row document 5', 'ok|');
        Observer.Expect('soap pg row document T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::SOAP, 'soap pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('soap pg row cardpart 5', 'ok|');
        Observer.Expect('soap pg row cardpart T', 'ok|');
        Observer.Expect('soap pg row listpart 5', 'ok|');
        Observer.Expect('soap pg row listpart T', 'ok|');
        Observer.Expect('soap pg row temp 5', 'ok|');
        Observer.Expect('soap pg row temp T', 'ok|');
        Observer.Expect('soap pg row view 5', 'ok|');
        Observer.Expect('soap pg row view T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::SOAP, 'soap pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::SOAP, 'soap pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::SOAP, 'soap tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::SOAP, 'soap cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('soap pg row extended 5', 'ok|');
        Observer.Expect('soap pg row extended T', 'ok|');
        Observer.Expect('soap pg row nosource 5', 'ok|');
        Observer.Expect('soap pg row nosource T', 'ok|');
        Observer.Expect('soap pg row api 5', 'ok|');
        Observer.Expect('soap pg row api T', 'ok|');
        Observer.Expect('soap tb row own 5', 'ok|');
        Observer.Expect('soap tb row own T', 'ok|');
        Observer.Expect('soap cu row own 5', 'ok|');
        Observer.Expect('soap cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::SOAP, 'soap own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::SOAP, 'soap own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::SOAP, 'soap own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('soap own cu none', 'ok|');
        Observer.Expect('soap own qy none', 'ok|');
        Observer.Expect('soap own tb none', 'ok|');
        Observer.Expect('soap own rp none', 'ok|');
        Observer.Expect('soap own pg none', 'ok|');
        Observer.Expect('soap own qy row 5', 'ok|');
        Observer.Expect('soap own qy row T', 'ok|');
        Observer.Expect('soap own rp row 5', 'ok|');
        Observer.Expect('soap own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure SOAP_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::SOAP, 'soap cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::SOAP, 'soap rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::SOAP, 'soap cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::SOAP, 'soap qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::SOAP, 'soap tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::SOAP, 'soap pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::SOAP, 'soap rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('soap cu missing none', 'ok|');
        Observer.Expect('soap qy missing none', 'ok|');
        Observer.Expect('soap tb missing none', 'ok|');
        Observer.Expect('soap pg missing none', 'ok|');
        Observer.Expect('soap rp missing none', 'ok|');
        Observer.Expect('soap cu missing cust 5', 'ok|');
        Observer.Expect('soap cu missing cust F', 'ok|');
        Observer.Expect('soap cu missing cust T', 'ok|');
        Observer.Expect('soap qy missing cust 5', 'ok|');
        Observer.Expect('soap qy missing cust F', 'ok|');
        Observer.Expect('soap qy missing cust T', 'ok|');
        Observer.Expect('soap tb missing cust 5', 'ok|');
        Observer.Expect('soap tb missing cust F', 'ok|');
        Observer.Expect('soap tb missing cust T', 'ok|');
        Observer.Expect('soap pg missing cust 5', 'ok|');
        Observer.Expect('soap pg missing cust F', 'ok|');
        Observer.Expect('soap pg missing cust T', 'ok|');
        Observer.Expect('soap rp missing cust 5', 'ok|');
        Observer.Expect('soap rp missing cust F', 'ok|');
        Observer.Expect('soap rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::OData, 'odata cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::OData, 'odata qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::OData, 'odata tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::OData, 'odata rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('odata cu cust 5', 'ok|');
        Observer.Expect('odata cu cust F', 'ok|');
        Observer.Expect('odata cu cust T', 'ok|');
        Observer.Expect('odata cu cust nocompany 5', 'ok|');
        Observer.Expect('odata cu cust nocompany F', 'ok|');
        Observer.Expect('odata cu cust nocompany T', 'ok|');
        Observer.Expect('odata qy cust 5', 'ok|');
        Observer.Expect('odata qy cust F', 'ok|');
        Observer.Expect('odata qy cust T', 'ok|');
        Observer.Expect('odata tb cust 5', 'ok|');
        Observer.Expect('odata tb cust F', 'ok|');
        Observer.Expect('odata tb cust T', 'ok|');
        Observer.Expect('odata rp cust 5', 'ok|');
        Observer.Expect('odata rp cust F', 'ok|');
        Observer.Expect('odata rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('odata pg SL own 516 5', 'ok|');
        Observer.Expect('odata pg SL own 516 F', 'ok|');
        Observer.Expect('odata pg SL own 516 T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::OData, 'odata pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('odata pg SL on card 5', 'ok|');
        Observer.Expect('odata pg SL on card F', 'ok|');
        Observer.Expect('odata pg SL on card T', 'ok|');
        Observer.Expect('odata pg SL on custlist 5', 'ok|');
        Observer.Expect('odata pg SL on custlist F', 'ok|');
        Observer.Expect('odata pg SL on custlist T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::OData, 'odata pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('odata pg ILE own 38 5', 'ok|');
        Observer.Expect('odata pg ILE own 38 F', 'ok|');
        Observer.Expect('odata pg ILE own 38 T', 'ok|');
        Observer.Expect('odata pg ILE on card 5', 'ok|');
        Observer.Expect('odata pg ILE on card F', 'ok|');
        Observer.Expect('odata pg ILE on card T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::OData, 'odata pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::OData, 'odata pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('odata pg ILE on SL 5', 'ok|');
        Observer.Expect('odata pg ILE on SL F', 'ok|');
        Observer.Expect('odata pg ILE on SL T', 'ok|');
        Observer.Expect('odata pg SL on ILE 5', 'ok|');
        Observer.Expect('odata pg SL on ILE F', 'ok|');
        Observer.Expect('odata pg SL on ILE T', 'ok|');
        Observer.Expect('odata pg cust on SL 5', 'ok|');
        Observer.Expect('odata pg cust on SL F', 'ok|');
        Observer.Expect('odata pg cust on SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::OData, 'odata tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::OData, 'odata cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::OData, 'odata rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::OData, 'odata qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('odata tb SL own 5', 'ok|');
        Observer.Expect('odata tb SL own F', 'ok|');
        Observer.Expect('odata tb SL own T', 'ok|');
        Observer.Expect('odata tb SL on cust 5', 'ok|');
        Observer.Expect('odata tb SL on cust F', 'ok|');
        Observer.Expect('odata tb SL on cust T', 'ok|');
        Observer.Expect('odata cu SL 5', 'ok|');
        Observer.Expect('odata cu SL F', 'ok|');
        Observer.Expect('odata cu SL T', 'ok|');
        Observer.Expect('odata rp SL 5', 'ok|');
        Observer.Expect('odata rp SL F', 'ok|');
        Observer.Expect('odata rp SL T', 'ok|');
        Observer.Expect('odata qy SL 5', 'ok|');
        Observer.Expect('odata qy SL F', 'ok|');
        Observer.Expect('odata qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::OData, 'odata tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::OData, 'odata tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::OData, 'odata cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::OData, 'odata rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::OData, 'odata qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('odata tb ILE own 5', 'ok|');
        Observer.Expect('odata tb ILE own F', 'ok|');
        Observer.Expect('odata tb ILE own T', 'ok|');
        Observer.Expect('odata tb ILE on SL 5', 'ok|');
        Observer.Expect('odata tb ILE on SL F', 'ok|');
        Observer.Expect('odata tb ILE on SL T', 'ok|');
        Observer.Expect('odata cu ILE 5', 'ok|');
        Observer.Expect('odata cu ILE F', 'ok|');
        Observer.Expect('odata cu ILE T', 'ok|');
        Observer.Expect('odata rp ILE 5', 'ok|');
        Observer.Expect('odata rp ILE F', 'ok|');
        Observer.Expect('odata rp ILE T', 'ok|');
        Observer.Expect('odata qy ILE 5', 'ok|');
        Observer.Expect('odata qy ILE F', 'ok|');
        Observer.Expect('odata qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::OData, 'odata pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::OData, 'odata pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::OData, 'odata pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::OData, 'odata pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('odata pg row card 5', 'ok|');
        Observer.Expect('odata pg row card T', 'ok|');
        Observer.Expect('odata pg row list 5', 'ok|');
        Observer.Expect('odata pg row list T', 'ok|');
        Observer.Expect('odata pg row worksheet 5', 'ok|');
        Observer.Expect('odata pg row worksheet T', 'ok|');
        Observer.Expect('odata pg row document 5', 'ok|');
        Observer.Expect('odata pg row document T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::OData, 'odata pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::OData, 'odata pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::OData, 'odata pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::OData, 'odata pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('odata pg row cardpart 5', 'ok|');
        Observer.Expect('odata pg row cardpart T', 'ok|');
        Observer.Expect('odata pg row listpart 5', 'ok|');
        Observer.Expect('odata pg row listpart T', 'ok|');
        Observer.Expect('odata pg row temp 5', 'ok|');
        Observer.Expect('odata pg row temp T', 'ok|');
        Observer.Expect('odata pg row view 5', 'ok|');
        Observer.Expect('odata pg row view T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::OData, 'odata pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::OData, 'odata pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::OData, 'odata pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::OData, 'odata tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::OData, 'odata cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('odata pg row extended 5', 'ok|');
        Observer.Expect('odata pg row extended T', 'ok|');
        Observer.Expect('odata pg row nosource 5', 'ok|');
        Observer.Expect('odata pg row nosource T', 'ok|');
        Observer.Expect('odata pg row api 5', 'ok|');
        Observer.Expect('odata pg row api T', 'ok|');
        Observer.Expect('odata tb row own 5', 'ok|');
        Observer.Expect('odata tb row own T', 'ok|');
        Observer.Expect('odata cu row own 5', 'ok|');
        Observer.Expect('odata cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::OData, 'odata own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::OData, 'odata own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::OData, 'odata own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::OData, 'odata own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::OData, 'odata own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::OData, 'odata own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::OData, 'odata own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('odata own cu none', 'ok|');
        Observer.Expect('odata own qy none', 'ok|');
        Observer.Expect('odata own tb none', 'ok|');
        Observer.Expect('odata own rp none', 'ok|');
        Observer.Expect('odata own pg none', 'ok|');
        Observer.Expect('odata own qy row 5', 'ok|');
        Observer.Expect('odata own qy row T', 'ok|');
        Observer.Expect('odata own rp row 5', 'ok|');
        Observer.Expect('odata own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure OData_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::OData, 'odata cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::OData, 'odata qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::OData, 'odata tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::OData, 'odata pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::OData, 'odata rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::OData, 'odata cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::OData, 'odata qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::OData, 'odata tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::OData, 'odata pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::OData, 'odata rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('odata cu missing none', 'ok|');
        Observer.Expect('odata qy missing none', 'ok|');
        Observer.Expect('odata tb missing none', 'ok|');
        Observer.Expect('odata pg missing none', 'ok|');
        Observer.Expect('odata rp missing none', 'ok|');
        Observer.Expect('odata cu missing cust 5', 'ok|');
        Observer.Expect('odata cu missing cust F', 'ok|');
        Observer.Expect('odata cu missing cust T', 'ok|');
        Observer.Expect('odata qy missing cust 5', 'ok|');
        Observer.Expect('odata qy missing cust F', 'ok|');
        Observer.Expect('odata qy missing cust T', 'ok|');
        Observer.Expect('odata tb missing cust 5', 'ok|');
        Observer.Expect('odata tb missing cust F', 'ok|');
        Observer.Expect('odata tb missing cust T', 'ok|');
        Observer.Expect('odata pg missing cust 5', 'ok|');
        Observer.Expect('odata pg missing cust F', 'ok|');
        Observer.Expect('odata pg missing cust T', 'ok|');
        Observer.Expect('odata rp missing cust 5', 'ok|');
        Observer.Expect('odata rp missing cust F', 'ok|');
        Observer.Expect('odata rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('odatav4 cu cust 5', 'ok|');
        Observer.Expect('odatav4 cu cust F', 'ok|');
        Observer.Expect('odatav4 cu cust T', 'ok|');
        Observer.Expect('odatav4 cu cust nocompany 5', 'ok|');
        Observer.Expect('odatav4 cu cust nocompany F', 'ok|');
        Observer.Expect('odatav4 cu cust nocompany T', 'ok|');
        Observer.Expect('odatav4 qy cust 5', 'ok|');
        Observer.Expect('odatav4 qy cust F', 'ok|');
        Observer.Expect('odatav4 qy cust T', 'ok|');
        Observer.Expect('odatav4 tb cust 5', 'ok|');
        Observer.Expect('odatav4 tb cust F', 'ok|');
        Observer.Expect('odatav4 tb cust T', 'ok|');
        Observer.Expect('odatav4 rp cust 5', 'ok|');
        Observer.Expect('odatav4 rp cust F', 'ok|');
        Observer.Expect('odatav4 rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('odatav4 pg SL own 516 5', 'ok|');
        Observer.Expect('odatav4 pg SL own 516 F', 'ok|');
        Observer.Expect('odatav4 pg SL own 516 T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('odatav4 pg SL on card 5', 'ok|');
        Observer.Expect('odatav4 pg SL on card F', 'ok|');
        Observer.Expect('odatav4 pg SL on card T', 'ok|');
        Observer.Expect('odatav4 pg SL on custlist 5', 'ok|');
        Observer.Expect('odatav4 pg SL on custlist F', 'ok|');
        Observer.Expect('odatav4 pg SL on custlist T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('odatav4 pg ILE own 38 5', 'ok|');
        Observer.Expect('odatav4 pg ILE own 38 F', 'ok|');
        Observer.Expect('odatav4 pg ILE own 38 T', 'ok|');
        Observer.Expect('odatav4 pg ILE on card 5', 'ok|');
        Observer.Expect('odatav4 pg ILE on card F', 'ok|');
        Observer.Expect('odatav4 pg ILE on card T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('odatav4 pg ILE on SL 5', 'ok|');
        Observer.Expect('odatav4 pg ILE on SL F', 'ok|');
        Observer.Expect('odatav4 pg ILE on SL T', 'ok|');
        Observer.Expect('odatav4 pg SL on ILE 5', 'ok|');
        Observer.Expect('odatav4 pg SL on ILE F', 'ok|');
        Observer.Expect('odatav4 pg SL on ILE T', 'ok|');
        Observer.Expect('odatav4 pg cust on SL 5', 'ok|');
        Observer.Expect('odatav4 pg cust on SL F', 'ok|');
        Observer.Expect('odatav4 pg cust on SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::ODataV4, 'odatav4 qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('odatav4 tb SL own 5', 'ok|');
        Observer.Expect('odatav4 tb SL own F', 'ok|');
        Observer.Expect('odatav4 tb SL own T', 'ok|');
        Observer.Expect('odatav4 tb SL on cust 5', 'ok|');
        Observer.Expect('odatav4 tb SL on cust F', 'ok|');
        Observer.Expect('odatav4 tb SL on cust T', 'ok|');
        Observer.Expect('odatav4 cu SL 5', 'ok|');
        Observer.Expect('odatav4 cu SL F', 'ok|');
        Observer.Expect('odatav4 cu SL T', 'ok|');
        Observer.Expect('odatav4 rp SL 5', 'ok|');
        Observer.Expect('odatav4 rp SL F', 'ok|');
        Observer.Expect('odatav4 rp SL T', 'ok|');
        Observer.Expect('odatav4 qy SL 5', 'ok|');
        Observer.Expect('odatav4 qy SL F', 'ok|');
        Observer.Expect('odatav4 qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::ODataV4, 'odatav4 qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('odatav4 tb ILE own 5', 'ok|');
        Observer.Expect('odatav4 tb ILE own F', 'ok|');
        Observer.Expect('odatav4 tb ILE own T', 'ok|');
        Observer.Expect('odatav4 tb ILE on SL 5', 'ok|');
        Observer.Expect('odatav4 tb ILE on SL F', 'ok|');
        Observer.Expect('odatav4 tb ILE on SL T', 'ok|');
        Observer.Expect('odatav4 cu ILE 5', 'ok|');
        Observer.Expect('odatav4 cu ILE F', 'ok|');
        Observer.Expect('odatav4 cu ILE T', 'ok|');
        Observer.Expect('odatav4 rp ILE 5', 'ok|');
        Observer.Expect('odatav4 rp ILE F', 'ok|');
        Observer.Expect('odatav4 rp ILE T', 'ok|');
        Observer.Expect('odatav4 qy ILE 5', 'ok|');
        Observer.Expect('odatav4 qy ILE F', 'ok|');
        Observer.Expect('odatav4 qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('odatav4 pg row card 5', 'ok|');
        Observer.Expect('odatav4 pg row card T', 'ok|');
        Observer.Expect('odatav4 pg row list 5', 'ok|');
        Observer.Expect('odatav4 pg row list T', 'ok|');
        Observer.Expect('odatav4 pg row worksheet 5', 'ok|');
        Observer.Expect('odatav4 pg row worksheet T', 'ok|');
        Observer.Expect('odatav4 pg row document 5', 'ok|');
        Observer.Expect('odatav4 pg row document T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('odatav4 pg row cardpart 5', 'ok|');
        Observer.Expect('odatav4 pg row cardpart T', 'ok|');
        Observer.Expect('odatav4 pg row listpart 5', 'ok|');
        Observer.Expect('odatav4 pg row listpart T', 'ok|');
        Observer.Expect('odatav4 pg row temp 5', 'ok|');
        Observer.Expect('odatav4 pg row temp T', 'ok|');
        Observer.Expect('odatav4 pg row view 5', 'ok|');
        Observer.Expect('odatav4 pg row view T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('odatav4 pg row extended 5', 'ok|');
        Observer.Expect('odatav4 pg row extended T', 'ok|');
        Observer.Expect('odatav4 pg row nosource 5', 'ok|');
        Observer.Expect('odatav4 pg row nosource T', 'ok|');
        Observer.Expect('odatav4 pg row api 5', 'ok|');
        Observer.Expect('odatav4 pg row api T', 'ok|');
        Observer.Expect('odatav4 tb row own 5', 'ok|');
        Observer.Expect('odatav4 tb row own T', 'ok|');
        Observer.Expect('odatav4 cu row own 5', 'ok|');
        Observer.Expect('odatav4 cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::ODataV4, 'odatav4 own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::ODataV4, 'odatav4 own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::ODataV4, 'odatav4 own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('odatav4 own cu none', 'ok|');
        Observer.Expect('odatav4 own qy none', 'ok|');
        Observer.Expect('odatav4 own tb none', 'ok|');
        Observer.Expect('odatav4 own rp none', 'ok|');
        Observer.Expect('odatav4 own pg none', 'ok|');
        Observer.Expect('odatav4 own qy row 5', 'ok|');
        Observer.Expect('odatav4 own qy row T', 'ok|');
        Observer.Expect('odatav4 own rp row 5', 'ok|');
        Observer.Expect('odatav4 own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure ODataV4_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::ODataV4, 'odatav4 cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::ODataV4, 'odatav4 rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::ODataV4, 'odatav4 cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::ODataV4, 'odatav4 rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('odatav4 cu missing none', 'ok|');
        Observer.Expect('odatav4 qy missing none', 'ok|');
        Observer.Expect('odatav4 tb missing none', 'ok|');
        Observer.Expect('odatav4 pg missing none', 'ok|');
        Observer.Expect('odatav4 rp missing none', 'ok|');
        Observer.Expect('odatav4 cu missing cust 5', 'ok|');
        Observer.Expect('odatav4 cu missing cust F', 'ok|');
        Observer.Expect('odatav4 cu missing cust T', 'ok|');
        Observer.Expect('odatav4 qy missing cust 5', 'ok|');
        Observer.Expect('odatav4 qy missing cust F', 'ok|');
        Observer.Expect('odatav4 qy missing cust T', 'ok|');
        Observer.Expect('odatav4 tb missing cust 5', 'ok|');
        Observer.Expect('odatav4 tb missing cust F', 'ok|');
        Observer.Expect('odatav4 tb missing cust T', 'ok|');
        Observer.Expect('odatav4 pg missing cust 5', 'ok|');
        Observer.Expect('odatav4 pg missing cust F', 'ok|');
        Observer.Expect('odatav4 pg missing cust T', 'ok|');
        Observer.Expect('odatav4 rp missing cust 5', 'ok|');
        Observer.Expect('odatav4 rp missing cust F', 'ok|');
        Observer.Expect('odatav4 rp missing cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g1()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api cu cust', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Api, 'api cu cust nocompany', '', ObjectType::Codeunit, Codeunit::"Sales-Post", 1);
        Modes(Observer, ClientType::Api, 'api qy cust', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 1);
        Modes(Observer, ClientType::Api, 'api tb cust', CompanyName(), ObjectType::Table, Database::Customer, 1);
        Modes(Observer, ClientType::Api, 'api rp cust', CompanyName(), ObjectType::Report, Report::"Customer - List", 1);
        Observer.Expect('api cu cust 5', 'ok|');
        Observer.Expect('api cu cust F', 'ok|');
        Observer.Expect('api cu cust T', 'ok|');
        Observer.Expect('api cu cust nocompany 5', 'ok|');
        Observer.Expect('api cu cust nocompany F', 'ok|');
        Observer.Expect('api cu cust nocompany T', 'ok|');
        Observer.Expect('api qy cust 5', 'ok|');
        Observer.Expect('api qy cust F', 'ok|');
        Observer.Expect('api qy cust T', 'ok|');
        Observer.Expect('api tb cust 5', 'ok|');
        Observer.Expect('api tb cust F', 'ok|');
        Observer.Expect('api tb cust T', 'ok|');
        Observer.Expect('api rp cust 5', 'ok|');
        Observer.Expect('api rp cust F', 'ok|');
        Observer.Expect('api rp cust T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g2()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api pg SL own 516', CompanyName(), ObjectType::Page, Page::"Sales Lines", 2);
        Observer.Expect('api pg SL own 516 5', 'ok|');
        Observer.Expect('api pg SL own 516 F', 'ok|');
        Observer.Expect('api pg SL own 516 T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g2b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api pg SL on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 2);
        Modes(Observer, ClientType::Api, 'api pg SL on custlist', CompanyName(), ObjectType::Page, Page::"Customer List", 2);
        Observer.Expect('api pg SL on card 5', 'ok|');
        Observer.Expect('api pg SL on card F', 'ok|');
        Observer.Expect('api pg SL on card T', 'ok|');
        Observer.Expect('api pg SL on custlist 5', 'ok|');
        Observer.Expect('api pg SL on custlist F', 'ok|');
        Observer.Expect('api pg SL on custlist T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g3()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api pg ILE own 38', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 3);
        Modes(Observer, ClientType::Api, 'api pg ILE on card', CompanyName(), ObjectType::Page, Page::"Customer Card", 3);
        Observer.Expect('api pg ILE own 38 5', 'ok|');
        Observer.Expect('api pg ILE own 38 F', 'ok|');
        Observer.Expect('api pg ILE own 38 T', 'ok|');
        Observer.Expect('api pg ILE on card 5', 'ok|');
        Observer.Expect('api pg ILE on card F', 'ok|');
        Observer.Expect('api pg ILE on card T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g3b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api pg ILE on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 3);
        Modes(Observer, ClientType::Api, 'api pg SL on ILE', CompanyName(), ObjectType::Page, Page::"Item Ledger Entries", 2);
        Modes(Observer, ClientType::Api, 'api pg cust on SL', CompanyName(), ObjectType::Page, Page::"Sales Lines", 1);
        Observer.Expect('api pg ILE on SL 5', 'ok|');
        Observer.Expect('api pg ILE on SL F', 'ok|');
        Observer.Expect('api pg ILE on SL T', 'ok|');
        Observer.Expect('api pg SL on ILE 5', 'ok|');
        Observer.Expect('api pg SL on ILE F', 'ok|');
        Observer.Expect('api pg SL on ILE T', 'ok|');
        Observer.Expect('api pg cust on SL 5', 'ok|');
        Observer.Expect('api pg cust on SL F', 'ok|');
        Observer.Expect('api pg cust on SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g4()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api tb SL own', CompanyName(), ObjectType::Table, Database::"Sales Line", 2);
        Modes(Observer, ClientType::Api, 'api tb SL on cust', CompanyName(), ObjectType::Table, Database::Customer, 2);
        Modes(Observer, ClientType::Api, 'api cu SL', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 2);
        Modes(Observer, ClientType::Api, 'api rp SL', CompanyName(), ObjectType::Report, Report::"Customer - List", 2);
        Modes(Observer, ClientType::Api, 'api qy SL', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 2);
        Observer.Expect('api tb SL own 5', 'ok|');
        Observer.Expect('api tb SL own F', 'ok|');
        Observer.Expect('api tb SL own T', 'ok|');
        Observer.Expect('api tb SL on cust 5', 'ok|');
        Observer.Expect('api tb SL on cust F', 'ok|');
        Observer.Expect('api tb SL on cust T', 'ok|');
        Observer.Expect('api cu SL 5', 'ok|');
        Observer.Expect('api cu SL F', 'ok|');
        Observer.Expect('api cu SL T', 'ok|');
        Observer.Expect('api rp SL 5', 'ok|');
        Observer.Expect('api rp SL F', 'ok|');
        Observer.Expect('api rp SL T', 'ok|');
        Observer.Expect('api qy SL 5', 'ok|');
        Observer.Expect('api qy SL F', 'ok|');
        Observer.Expect('api qy SL T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g5()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Modes(Observer, ClientType::Api, 'api tb ILE own', CompanyName(), ObjectType::Table, Database::"Item Ledger Entry", 3);
        Modes(Observer, ClientType::Api, 'api tb ILE on SL', CompanyName(), ObjectType::Table, Database::"Sales Line", 3);
        Modes(Observer, ClientType::Api, 'api cu ILE', CompanyName(), ObjectType::Codeunit, Codeunit::"Sales-Post", 3);
        Modes(Observer, ClientType::Api, 'api rp ILE', CompanyName(), ObjectType::Report, Report::"Customer - List", 3);
        Modes(Observer, ClientType::Api, 'api qy ILE', CompanyName(), ObjectType::Query, Query::"Top Customer Overview", 3);
        Observer.Expect('api tb ILE own 5', 'ok|');
        Observer.Expect('api tb ILE own F', 'ok|');
        Observer.Expect('api tb ILE own T', 'ok|');
        Observer.Expect('api tb ILE on SL 5', 'ok|');
        Observer.Expect('api tb ILE on SL F', 'ok|');
        Observer.Expect('api tb ILE on SL T', 'ok|');
        Observer.Expect('api cu ILE 5', 'ok|');
        Observer.Expect('api cu ILE F', 'ok|');
        Observer.Expect('api cu ILE T', 'ok|');
        Observer.Expect('api rp ILE 5', 'ok|');
        Observer.Expect('api rp ILE F', 'ok|');
        Observer.Expect('api rp ILE T', 'ok|');
        Observer.Expect('api qy ILE 5', 'ok|');
        Observer.Expect('api qy ILE F', 'ok|');
        Observer.Expect('api qy ILE T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g8a()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Api, 'api pg row card', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 4);
        Two(Observer, ClientType::Api, 'api pg row list', CompanyName(), ObjectType::Page, Page::"GU7586 RC List", 4);
        Two(Observer, ClientType::Api, 'api pg row worksheet', CompanyName(), ObjectType::Page, Page::"GU7586 RC Worksheet", 4);
        Two(Observer, ClientType::Api, 'api pg row document', CompanyName(), ObjectType::Page, Page::"GU7586 RC Document", 4);
        Observer.Expect('api pg row card 5', 'ok|');
        Observer.Expect('api pg row card T', 'ok|');
        Observer.Expect('api pg row list 5', 'ok|');
        Observer.Expect('api pg row list T', 'ok|');
        Observer.Expect('api pg row worksheet 5', 'ok|');
        Observer.Expect('api pg row worksheet T', 'ok|');
        Observer.Expect('api pg row document 5', 'ok|');
        Observer.Expect('api pg row document T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g8b()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Api, 'api pg row cardpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC CardPart", 4);
        Two(Observer, ClientType::Api, 'api pg row listpart', CompanyName(), ObjectType::Page, Page::"GU7586 RC ListPart", 4);
        Two(Observer, ClientType::Api, 'api pg row temp', CompanyName(), ObjectType::Page, Page::"GU7586 RC Temp", 4);
        Two(Observer, ClientType::Api, 'api pg row view', CompanyName(), ObjectType::Page, Page::"GU7586 RC View", 4);
        Observer.Expect('api pg row cardpart 5', 'ok|');
        Observer.Expect('api pg row cardpart T', 'ok|');
        Observer.Expect('api pg row listpart 5', 'ok|');
        Observer.Expect('api pg row listpart T', 'ok|');
        Observer.Expect('api pg row temp 5', 'ok|');
        Observer.Expect('api pg row temp T', 'ok|');
        Observer.Expect('api pg row view 5', 'ok|');
        Observer.Expect('api pg row view T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g8c()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Two(Observer, ClientType::Api, 'api pg row extended', CompanyName(), ObjectType::Page, Page::"GU7586 RC Extended", 4);
        Two(Observer, ClientType::Api, 'api pg row nosource', CompanyName(), ObjectType::Page, Page::"GU7586 RC NoSource", 4);
        Two(Observer, ClientType::Api, 'api pg row api', CompanyName(), ObjectType::Page, Page::"GU7586 RC Api", 4);
        Two(Observer, ClientType::Api, 'api tb row own', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 4);
        Two(Observer, ClientType::Api, 'api cu row own', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 4);
        Observer.Expect('api pg row extended 5', 'ok|');
        Observer.Expect('api pg row extended T', 'ok|');
        Observer.Expect('api pg row nosource 5', 'ok|');
        Observer.Expect('api pg row nosource T', 'ok|');
        Observer.Expect('api pg row api 5', 'ok|');
        Observer.Expect('api pg row api T', 'ok|');
        Observer.Expect('api tb row own 5', 'ok|');
        Observer.Expect('api tb row own T', 'ok|');
        Observer.Expect('api cu row own 5', 'ok|');
        Observer.Expect('api cu row own T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g9()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Api, 'api own cu none', CompanyName(), ObjectType::Codeunit, Codeunit::"GU7586 RC Row Code", 0, 0);
        Cell(Observer, ClientType::Api, 'api own qy none', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 0, 0);
        Cell(Observer, ClientType::Api, 'api own tb none', CompanyName(), ObjectType::Table, Database::"GU7586 RC Row", 0, 0);
        Cell(Observer, ClientType::Api, 'api own rp none', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 0, 0);
        Cell(Observer, ClientType::Api, 'api own pg none', CompanyName(), ObjectType::Page, Page::"GU7586 RC Card", 0, 0);
        Two(Observer, ClientType::Api, 'api own qy row', CompanyName(), ObjectType::Query, Query::"GU7586 RC Query", 4);
        Two(Observer, ClientType::Api, 'api own rp row', CompanyName(), ObjectType::Report, Report::"GU7586 RC Report", 4);
        Observer.Expect('api own cu none', 'ok|');
        Observer.Expect('api own qy none', 'ok|');
        Observer.Expect('api own tb none', 'ok|');
        Observer.Expect('api own rp none', 'ok|');
        Observer.Expect('api own pg none', 'ok|');
        Observer.Expect('api own qy row 5', 'ok|');
        Observer.Expect('api own qy row T', 'ok|');
        Observer.Expect('api own rp row 5', 'ok|');
        Observer.Expect('api own rp row T', 'ok|');
        Observer.Verify();
    end;

    [Test]
    procedure Api_g6()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Cell(Observer, ClientType::Api, 'api cu missing none', CompanyName(), ObjectType::Codeunit, 2147483647, 0, 0);
        Cell(Observer, ClientType::Api, 'api qy missing none', CompanyName(), ObjectType::Query, 2147483647, 0, 0);
        Cell(Observer, ClientType::Api, 'api tb missing none', CompanyName(), ObjectType::Table, 2147483647, 0, 0);
        Cell(Observer, ClientType::Api, 'api pg missing none', CompanyName(), ObjectType::Page, 2147483647, 0, 0);
        Cell(Observer, ClientType::Api, 'api rp missing none', CompanyName(), ObjectType::Report, 2147483647, 0, 0);
        Modes(Observer, ClientType::Api, 'api cu missing cust', CompanyName(), ObjectType::Codeunit, 2147483647, 1);
        Modes(Observer, ClientType::Api, 'api qy missing cust', CompanyName(), ObjectType::Query, 2147483647, 1);
        Modes(Observer, ClientType::Api, 'api tb missing cust', CompanyName(), ObjectType::Table, 2147483647, 1);
        Modes(Observer, ClientType::Api, 'api pg missing cust', CompanyName(), ObjectType::Page, 2147483647, 1);
        Modes(Observer, ClientType::Api, 'api rp missing cust', CompanyName(), ObjectType::Report, 2147483647, 1);
        Observer.Expect('api cu missing none', 'ok|');
        Observer.Expect('api qy missing none', 'ok|');
        Observer.Expect('api tb missing none', 'ok|');
        Observer.Expect('api pg missing none', 'ok|');
        Observer.Expect('api rp missing none', 'ok|');
        Observer.Expect('api cu missing cust 5', 'ok|');
        Observer.Expect('api cu missing cust F', 'ok|');
        Observer.Expect('api cu missing cust T', 'ok|');
        Observer.Expect('api qy missing cust 5', 'ok|');
        Observer.Expect('api qy missing cust F', 'ok|');
        Observer.Expect('api qy missing cust T', 'ok|');
        Observer.Expect('api tb missing cust 5', 'ok|');
        Observer.Expect('api tb missing cust F', 'ok|');
        Observer.Expect('api tb missing cust T', 'ok|');
        Observer.Expect('api pg missing cust 5', 'ok|');
        Observer.Expect('api pg missing cust F', 'ok|');
        Observer.Expect('api pg missing cust T', 'ok|');
        Observer.Expect('api rp missing cust 5', 'ok|');
        Observer.Expect('api rp missing cust F', 'ok|');
        Observer.Expect('api rp missing cust T', 'ok|');
        Observer.Verify();
    end;
}

codeunit 84802 "GU7586 Api Company Ids"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure IdIn(Url: Text): Text
    var
        At: Integer;
        Rest: Text;
        Close: Integer;
    begin
        At := StrPos(Url, '/companies(');
        if At = 0 then
            exit('none');
        Rest := CopyStr(Url, At + 11);
        Close := StrPos(Rest, ')');
        exit(CopyStr(Rest, 1, Close - 1));
    end;

    local procedure Show(Tag: Text; Name: Text; var Co: Record Company)
    var
        Id: Text;
    begin
        Id := IdIn(GetUrl(ClientType::Api, Name));
        Observer.Observe(Tag + ' address has an id', Format(Id <> 'none'));
        Observer.Observe(Tag + ' id = Company.Id', Format(Id = LowerCase(DelChr(Format(Co.Id), '=', '{}'))));
        Observer.Observe(Tag + ' id = Company.SystemId', Format(Id = LowerCase(DelChr(Format(Co.SystemId), '=', '{}'))));
        Observer.Observe(Tag + ' Id = SystemId', Format(Co.Id = Co.SystemId));
        Observer.Expect(Tag + ' address has an id', 'Yes');
        Observer.Expect(Tag + ' id = Company.Id', 'Yes');
        Observer.Expect(Tag + ' id = Company.SystemId', 'Yes');
        Observer.Expect(Tag + ' Id = SystemId', 'Yes');
    end;

    [Test]
    procedure GetUrl_Api_SessionCompany_Id()
    var
        Co: Record Company;
    begin
        Co.Get(CompanyName());
        Show('session', CompanyName(), Co);
        Observer.Verify();
    end;

    [Test]
    procedure GetUrl_Api_MyCompany_Id()
    var
        Co: Record Company;
    begin
        Co.Get('My Company');
        Show('my company', 'My Company', Co);
        Observer.Verify();
    end;

    // A company the test inserts (rolled back with the test); a display name is not a name of the company.
    [Test]
    procedure GetUrl_Api_InsertedCompany_Id()
    var
        Created: Record Company;
    begin
        Created.Init();
        Created.Name := 'Plain';
        Created."Display Name" := 'Shown';
        Created.Insert();
        Show('inserted', 'Plain', Created);
        Observer.Observe('display name', GetUrl(ClientType::Api, 'Shown'));
        Observer.Expect('display name', '');
        Observer.Verify();
    end;
}
