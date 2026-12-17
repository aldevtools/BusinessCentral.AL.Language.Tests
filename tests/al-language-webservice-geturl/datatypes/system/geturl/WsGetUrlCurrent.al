// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: own objects 97410-97417 (this file); more cells and objects 97400, 97401, 97418, 97419, 97428, 97429 in WsGetUrlCurrentMore.al
// Probe (observe only): GetUrl(ClientType::Current, ...) in a web-service session, where CurrentClientType is ODataV4 (al-runner
//   issue 9707, the --no-client option of al-runner). Each cell gives the text of ClientType::Current, ODataV4 and Web with the same
//   arguments. The scheme and host name are replaced by <host> (the port stays): only the shape is compared.
//   Cells: no argument; a company (CompanyName(), the empty text, a company that does not exist, a company with & / ' and a
//   non-ASCII letter); CompanyName() with an object of each type (page, report, query, table, codeunit, xmlport); the codeunit that
//   is itself published as a web service; a Microsoft page; a page id of zero; a page without an id; a page with a record (no
//   UseFilters, UseFilters false, UseFilters true); the empty company with a page.
// How to run: publish this app alone. Codeunit 97414 is the web service LTWSUGetUrlProbe; POST to
//   <ODataV4 base>/LTWSUGetUrlProbe_Observe?company=<company> with an empty JSON body. The answer holds one cell per line
//   (name=Current|ODataV4|Web). The test codeunit 97416 asserts the cells; the job "BC WebService" of ci.yml runs it (the other legs and the Windows
//   nightly have a session with a client).
// BC versions: 27, 28, 29

table 97410 "LT WSU Row"
{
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

page 97411 "LT WSU Card"
{
    PageType = Card;
    SourceTable = "LT WSU Row";
    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
        }
    }
}

report 97412 "LT WSU Report"
{
    ProcessingOnly = true;
    dataset
    {
        dataitem(Row; "LT WSU Row") { }
    }
}

query 97413 "LT WSU Query"
{
    elements
    {
        dataitem(Row; "LT WSU Row")
        {
            column(No; "No.") { }
        }
    }
}

codeunit 97414 "LT WSU GetUrl Probe"
{
    /// Every cell, one per line: name=Current|ODataV4|Web.
    procedure Observe(): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        More: Codeunit "LT WSU GetUrl More";
    begin
        More.InsertServiceRow();
        exit(Cells.All() + More.All());
    end;

    /// Runs the test codeunit 97416 under the TestRunner codeunit 97428 inside this web-service call; one line per test.
    procedure RunTests(): Text
    var
        Store: Codeunit "LT WSU Store";
    begin
        Codeunit.Run(Codeunit::"LT WSU Test Runner");
        exit(Store.Tests());
    end;
}

xmlport 97415 "LT WSU Xmlport"
{
    schema
    {
        textelement(Root)
        {
            tableelement(Row; "LT WSU Row")
            {
                fieldelement(No; Row."No.") { }
            }
        }
    }
}

codeunit 97417 "LT WSU GetUrl Cells"
{
    procedure All(): Text
    var
        Row: Record "LT WSU Row";
        Ref: RecordRef;
        Lines: TextBuilder;
    begin
        Lines.AppendLine('clienttype=' + Format(CurrentClientType()));
        Lines.AppendLine('company=' + CompanyName());
        Lines.AppendLine(Plain());
        Lines.AppendLine(Company('company_current', CompanyName()));
        Lines.AppendLine(Company('company_empty', ''));
        Lines.AppendLine(Company('company_mycompany', 'My Company'));
        Lines.AppendLine(Company('company_chars', 'A&B/C''D é'));
        Lines.AppendLine(Object('page', ObjectType::Page, Page::"LT WSU Card"));
        Lines.AppendLine(Object('report', ObjectType::Report, Report::"LT WSU Report"));
        Lines.AppendLine(Object('query', ObjectType::Query, Query::"LT WSU Query"));
        Lines.AppendLine(Object('table', ObjectType::Table, Database::"LT WSU Row"));
        Lines.AppendLine(Object('codeunit', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Cells"));
        Lines.AppendLine(Object('xmlport', ObjectType::XmlPort, Xmlport::"LT WSU Xmlport"));
        Lines.AppendLine(Object('codeunit_published', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Probe"));
        Lines.AppendLine(Object('page_microsoft_21', ObjectType::Page, 21));
        Lines.AppendLine(Object('page_zero', ObjectType::Page, 0));
        Lines.AppendLine(PageNoId());
        Lines.AppendLine(EmptyCompanyPage());
        Row."No." := 'WSU1';
        Row.Name := 'One';
        if not Row.Insert() then
            Row.Modify();
        Row.SetRange("No.", 'WSU1');
        Lines.AppendLine(PageRecord(Row));
        Lines.AppendLine(PageRecordFilters('page_record_usefilters_false', Row, false));
        Lines.AppendLine(PageRecordFilters('page_record_usefilters_true', Row, true));
        Ref.GetTable(Row);
        Lines.AppendLine(PageRecordRef(Ref));
        exit(Lines.ToText());
    end;

    procedure Plain(): Text
    begin
        exit(Cell('plain', GetUrl(ClientType::Current), GetUrl(ClientType::ODataV4), GetUrl(ClientType::Web)));
    end;

    procedure Company(Name: Text; Cmp: Text): Text
    begin
        exit(Cell(Name, GetUrl(ClientType::Current, Cmp), GetUrl(ClientType::ODataV4, Cmp), GetUrl(ClientType::Web, Cmp)));
    end;

    procedure Object(Name: Text; Kind: ObjectType; Id: Integer): Text
    begin
        exit(Cell(Name, GetUrl(ClientType::Current, CompanyName(), Kind, Id), GetUrl(ClientType::ODataV4, CompanyName(), Kind, Id),
            GetUrl(ClientType::Web, CompanyName(), Kind, Id)));
    end;

    procedure PageNoId(): Text
    begin
        exit(Cell('page_no_id', GetUrl(ClientType::Current, CompanyName(), ObjectType::Page),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page), GetUrl(ClientType::Web, CompanyName(), ObjectType::Page)));
    end;

    procedure EmptyCompanyPage(): Text
    begin
        exit(Cell('empty_company_page', GetUrl(ClientType::Current, '', ObjectType::Page, Page::"LT WSU Card"),
            GetUrl(ClientType::ODataV4, '', ObjectType::Page, Page::"LT WSU Card"), GetUrl(ClientType::Web, '', ObjectType::Page, Page::"LT WSU Card")));
    end;

    procedure PageRecord(var Row: Record "LT WSU Row"): Text
    begin
        exit(Cell('page_record', GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row),
            GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row)));
    end;

    procedure PageRecordFilters(Name: Text; var Row: Record "LT WSU Row"; UseFilters: Boolean): Text
    begin
        exit(Cell(Name, GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row, UseFilters),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row, UseFilters),
            GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Row, UseFilters)));
    end;

    procedure PageRecordRef(var Ref: RecordRef): Text
    begin
        exit(Cell('page_recordref', GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Ref),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Ref),
            GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, Page::"LT WSU Card", Ref)));
    end;

    procedure PageRecordAt(Name: Text; PageId: Integer; var Row: Record "LT WSU Row"; PassUseFilters: Boolean; UseFilters: Boolean): Text
    begin
        if PassUseFilters then
            exit(Cell(Name, GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, PageId, Row, UseFilters),
                GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, PageId, Row, UseFilters),
                GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, PageId, Row, UseFilters)));
        exit(Cell(Name, GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, PageId, Row),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, PageId, Row),
            GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, PageId, Row)));
    end;

    procedure PageRecordRefAt(Name: Text; PageId: Integer; var Ref: RecordRef; UseFilters: Boolean): Text
    begin
        exit(Cell(Name, GetUrl(ClientType::Current, CompanyName(), ObjectType::Page, PageId, Ref, UseFilters),
            GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, PageId, Ref, UseFilters),
            GetUrl(ClientType::Web, CompanyName(), ObjectType::Page, PageId, Ref, UseFilters)));
    end;

    local procedure Cell(Name: Text; Current: Text; ODataV4: Text; Web: Text): Text
    begin
        exit(Name + '=' + Norm(Current) + '|' + Norm(ODataV4) + '|' + Norm(Web));
    end;

    /// The URL with the scheme and host name replaced by <host>; the port and everything after it stay.
    procedure Norm(Url: Text): Text
    var
        p: Integer;
        Rest: Text;
        Authority: Text;
    begin
        p := StrPos(Url, '://');
        if p = 0 then
            exit(Url);
        Rest := CopyStr(Url, p + 3);
        p := StrPos(Rest, '/');
        if p = 0 then begin
            Authority := Rest;
            Rest := '';
        end else begin
            Authority := CopyStr(Rest, 1, p - 1);
            Rest := CopyStr(Rest, p);
        end;
        p := StrPos(Authority, ':');
        if p = 0 then
            exit('<host>' + Rest);
        exit('<host>' + CopyStr(Authority, p) + Rest);
    end;
}
