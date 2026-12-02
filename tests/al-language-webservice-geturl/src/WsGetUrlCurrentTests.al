// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: own objects 97410-97417 (WsGetUrlCurrent.al)
// The cells of WsGetUrlCurrent.al as asserts, measured in a web-service session (the ODataV4 unbound action LTWSTestRunner_RunTests of
//   tests/al-language-webservice-runner runs the tests) on BC 27.5, 28.5 and 29.0, the same in every cell (al-runner issue 9707). The scheme and host
//   name are replaced by <host>; the Web part of each cell is left out (it is the server's own web address).
//   Record forms (page with a record, UseFilters false and true, RecordRef) and the Microsoft page give the empty text, like every object form.
// How to run: in a web-service session only: the job "BC WebService" of ci.yml (.github/scripts/run-webservice-tests.sh), which lists this app.
//   The other legs and the Windows nightly cannot run it (their sessions have a client, where ClientType::Current is Web).
// BC versions: 27, 28, 29

codeunit 97416 "LT WSU GetUrl Tests"
{
    Subtype = Test;

    var
        Cells: Codeunit "LT WSU GetUrl Cells";

    local procedure Expect(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('Expected %1, actual %2', Expected, Actual);
    end;

    [Test]
    procedure WSU_ClientType_IsODataV4()
    begin
        Expect(Format(CurrentClientType()), 'ODataV4');
    end;

    [Test]
    procedure WSU_Current_Plain_IsODataV4Base()
    begin
        Expect(NoWeb(Cells.Plain()), 'plain=<host>:7048/BC/ODataV4|<host>:7048/BC/ODataV4');
    end;

    [Test]
    procedure WSU_Current_Company_IsODataV4Company()
    begin
        Expect(NoWeb(Cells.Company('c', 'My Company')), 'c=<host>:7048/BC/ODataV4/Company(''My%20Company'')|<host>:7048/BC/ODataV4/Company(''My%20Company'')');
        Expect(NoWeb(Cells.Company('c', '')), 'c=<host>:7048/BC/ODataV4|<host>:7048/BC/ODataV4');
        Expect(NoWeb(Cells.Company('c', 'A&B/C''D é')), 'c=<host>:7048/BC/ODataV4/Company(''A%26B%2FC%27%27D%20%C3%A9'')|<host>:7048/BC/ODataV4/Company(''A%26B%2FC%27%27D%20%C3%A9'')');
    end;

    [Test]
    procedure WSU_Current_Objects_AreEmpty()
    begin
        Expect(NoWeb(Cells.Object('o', ObjectType::Report, Report::"LT WSU Report")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Query, Query::"LT WSU Query")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Table, Database::"LT WSU Row")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Page, Page::"LT WSU Card")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Cells")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::XmlPort, Xmlport::"LT WSU Xmlport")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Probe")), 'o=|');
        Expect(NoWeb(Cells.Object('o', ObjectType::Page, 0)), 'o=|');
        Expect(NoWeb(Cells.PageNoId()), 'page_no_id=|');
        Expect(NoWeb(Cells.EmptyCompanyPage()), 'empty_company_page=|');
    end;

    [Test]
    procedure WSU_Current_PageWithRecord_IsEmpty()
    var
        Row: Record "LT WSU Row";
    begin
        SetRow(Row);
        Expect(NoWeb(Cells.PageRecord(Row)), 'page_record=|');
    end;

    [Test]
    procedure WSU_Current_PageWithRecord_UseFiltersFalse_IsEmpty()
    var
        Row: Record "LT WSU Row";
    begin
        SetRow(Row);
        Expect(NoWeb(Cells.PageRecordFilters('page_record_usefilters_false', Row, false)), 'page_record_usefilters_false=|');
    end;

    [Test]
    procedure WSU_Current_PageWithRecord_UseFiltersTrue_IsEmpty()
    var
        Row: Record "LT WSU Row";
    begin
        SetRow(Row);
        Expect(NoWeb(Cells.PageRecordFilters('page_record_usefilters_true', Row, true)), 'page_record_usefilters_true=|');
    end;

    [Test]
    procedure WSU_Current_PageWithRecordRef_IsEmpty()
    var
        Row: Record "LT WSU Row";
        Ref: RecordRef;
    begin
        SetRow(Row);
        Ref.GetTable(Row);
        Expect(NoWeb(Cells.PageRecordRef(Ref)), 'page_recordref=|');
    end;

    [Test]
    procedure WSU_Current_MicrosoftPage_IsEmpty()
    begin
        Expect(NoWeb(Cells.Object('page_microsoft_21', ObjectType::Page, 21)), 'page_microsoft_21=|');
    end;

    /// The row the record cells are read with (as Cells.All inserts it): one row, filtered on its number.
    local procedure SetRow(var Row: Record "LT WSU Row")
    begin
        Row."No." := 'WSU1';
        Row.Name := 'One';
        if not Row.Insert() then
            Row.Modify();
        Row.SetRange("No.", 'WSU1');
    end;

    /// The cell without its Web part, which holds the server's own web address.
    local procedure NoWeb(Cell: Text): Text
    begin
        exit(Cell.Substring(1, Cell.LastIndexOf('|') - 1));
    end;
}
