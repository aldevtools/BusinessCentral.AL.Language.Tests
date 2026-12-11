// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: own objects 97400, 97401, 97410-97419, 97428 and 97429 (WsGetUrlCurrent.al, WsGetUrlCurrentMore.al); Base Application
// The cells of WsGetUrlCurrent.al and WsGetUrlCurrentMore.al as asserts, generated from the observed cells (the leg log of the
//   observe commit; never typed by hand). Each cell is measured in a web-service session (its web service called as an ODataV4
//   unbound action, and again inside a test method) on local BC 27.5, 28.5 and 29.0, the same on each (al-runner issue 9707).
//   Each assert is the text of ClientType::Current, which is the text of ClientType::ODataV4 for the same arguments in every
//   cell (the Web part is the server's own web address and is left out; the scheme and host name are <host>).
// How to run: in a web-service session only: the job "BC WebService" of ci.yml (.github/scripts/run-webservice-tests.sh), which lists
//   this app (the ODataV4 unbound action LTWSTestRunner_RunTests of tests/al-language-webservice-runner runs the tests), or on a
//   local BC: codeunit 97414 RunTests (called over OData) runs this codeunit under the test runner codeunit 97428. The other legs
//   and the Windows nightly cannot run it (their sessions have a client, where ClientType::Current is Web).
// BC versions: 27, 28, 29

codeunit 97416 "LT WSU GetUrl Tests"
{
    Subtype = Test;

    var
        Everything: Text;

    trigger OnRun()
    begin
        Expect(Format(CurrentClientType()), 'ODataV4');
    end;

    [Test]
    procedure WSU_Cells_ClientType()
    begin
        Expect(Line('clienttype'), 'ODataV4');
        Expect(Line('login_clienttype'), 'ODataV4');
    end;

    [Test]
    procedure WSU_Cells_Company()
    begin
        Expect(Cell('plain'), '<host>:7048/BC/ODataV4|<host>:7048/BC/ODataV4');
        Expect(Cell('company_current'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')');
        Expect(Cell('company_empty'), '<host>:7048/BC/ODataV4|<host>:7048/BC/ODataV4');
        Expect(Cell('company_mycompany'), '<host>:7048/BC/ODataV4/Company(''My%20Company'')|<host>:7048/BC/ODataV4/Company(''My%20Company'')');
        Expect(Cell('company_chars'), '<host>:7048/BC/ODataV4/Company(''A%26B%2FC%27%27D%20%C3%A9'')|<host>:7048/BC/ODataV4/Company(''A%26B%2FC%27%27D%20%C3%A9'')');
        Expect(Cell('company_2'), '<host>:7048/BC/ODataV4/Company(''Company%202'')|<host>:7048/BC/ODataV4/Company(''Company%202'')');
        Expect(Cell('company_percent'), '<host>:7048/BC/ODataV4/Company(''A%25B'')|<host>:7048/BC/ODataV4/Company(''A%25B'')');
    end;

    [Test]
    procedure WSU_Cells_Objects()
    begin
        Expect(Cell('page'), '|');
        Expect(Cell('report'), '|');
        Expect(Cell('query'), '|');
        Expect(Cell('table'), '|');
        Expect(Cell('codeunit'), '|');
        Expect(Cell('xmlport'), '|');
        Expect(Cell('codeunit_published'), '|');
        Expect(Cell('page_microsoft_21'), '|');
        Expect(Cell('page_zero'), '|');
        Expect(Cell('page_no_id'), '|');
        Expect(Cell('page_negative'), '|');
        Expect(Cell('page_undeclared'), '|');
        Expect(Cell('page_list'), '|');
        Expect(Cell('page_published'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard');
        Expect(Cell('codeunit_row_inserted'), '|');
        Expect(Cell('codeunit_web_service_row'), '|');
        Expect(Cell('page_web_service_row'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/AccountantPortalActivityCues|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/AccountantPortalActivityCues');
        Expect(Cell('page_row_inserted'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUInsertedCard|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUInsertedCard');
    end;

    [Test]
    procedure WSU_Cells_EmptyCompany()
    begin
        Expect(Cell('empty_company_page'), '|');
        Expect(Cell('empty_company_page_zero'), '|');
        Expect(Cell('empty_company_page_no_id'), '|');
        Expect(Cell('empty_company_report'), '|');
        Expect(Cell('empty_company_query'), '|');
        Expect(Cell('empty_company_table'), '|');
        Expect(Cell('empty_company_xmlport'), '|');
        Expect(Cell('empty_company_codeunit'), '|');
        Expect(Cell('empty_company_published'), '<host>:7048/BC/ODataV4/LTWSUPublishedCard|<host>:7048/BC/ODataV4/LTWSUPublishedCard');
    end;

    [Test]
    procedure WSU_Cells_Records()
    begin
        Expect(Cell('page_record'), '|');
        Expect(Cell('page_record_usefilters_false'), '|');
        Expect(Cell('page_record_usefilters_true'), '|');
        Expect(Cell('page_recordref'), '|');
        Expect(Cell('rec_unfiltered'), '|');
        Expect(Cell('rec_unfiltered_usefilters'), '|');
        Expect(Cell('rec_not_stored'), '|');
        Expect(Cell('rec_not_stored_filtered'), '|');
        Expect(Cell('rec_not_stored_usefilters'), '|');
        Expect(Cell('rec_other_filter'), '|');
        Expect(Cell('rec_other_filter_usefilters'), '|');
        Expect(Cell('rec_filter_name'), '|');
        Expect(Cell('rec_filter_name_usefilters'), '|');
        Expect(Cell('rec_list'), '|');
        Expect(Cell('rec_list_usefilters'), '|');
        Expect(Cell('rec_published'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard(''WSU1'')|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard(''WSU1'')');
        Expect(Cell('rec_published_usefilters'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard(''WSU1'')?$filter=No eq ''WSU1''|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/LTWSUPublishedCard(''WSU1'')?$filter=No eq ''WSU1''');
        Expect(Cell('rec_page_zero'), '|');
        Expect(Cell('rec_ref_usefilters_false'), '|');
        Expect(Cell('rec_ref_usefilters_true'), '|');
        Expect(Cell('rec_temp'), '|');
        Expect(Cell('rec_temp_usefilters'), '|');
    end;

    [Test]
    procedure WSU_Cells_Login()
    begin
        Expect(Line('login_plain'), '<host>:7048/BC/ODataV4');
        Expect(Line('login_company'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')');
    end;

    [Test]
    procedure WSU_Cells_OtherCompany()
    begin
        Expect(Cell('other_company_published'), '<host>:7048/BC/ODataV4/Company(''My%20Company'')/LTWSUPublishedCard|<host>:7048/BC/ODataV4/Company(''My%20Company'')/LTWSUPublishedCard');
        Expect(Cell('other_company_query'), '|');
        Expect(Cell('other_company_table'), '|');
        Expect(Cell('other_company_codeunit'), '|');
        Expect(Cell('other_company_xmlport'), '|');
        Expect(Cell('other_company_page'), '|');
        Expect(Cell('other_company_report'), '|');
    end;

    [Test]
    procedure WSU_Cells_ServiceRows()
    begin
        Expect(Cell('service_row_page_1314_empty_company'), '<host>:7048/BC/ODataV4/AccountantPortalActivityCues|<host>:7048/BC/ODataV4/AccountantPortalActivityCues');
        Expect(Cell('service_row_page_1314_other_company'), '<host>:7048/BC/ODataV4/Company(''My%20Company'')/AccountantPortalActivityCues|<host>:7048/BC/ODataV4/Company(''My%20Company'')/AccountantPortalActivityCues');
        Expect(Cell('service_row_query_100_empty_company'), '<host>:7048/BC/ODataV4/TopCustomerOverview|<host>:7048/BC/ODataV4/TopCustomerOverview');
        Expect(Cell('service_row_query_100_other_company'), '<host>:7048/BC/ODataV4/Company(''My%20Company'')/TopCustomerOverview|<host>:7048/BC/ODataV4/Company(''My%20Company'')/TopCustomerOverview');
        Expect(Cell('service_row_codeunit_1801_empty_company'), '|');
        Expect(Cell('service_row_codeunit_1801_other_company'), '|');
    end;

    [Test]
    procedure WSU_Cells_Microsoft()
    begin
        Expect(Cell('ms_table'), '|');
        ExpectExists('ms_table');
        Expect(Cell('ms_page_card'), '|');
        ExpectExists('ms_page_card');
        Expect(Cell('ms_page_list'), '|');
        ExpectExists('ms_page_list');
        Expect(Cell('ms_report'), '|');
        ExpectExists('ms_report');
        Expect(Cell('ms_query'), '<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/TopCustomerOverview|<host>:7048/BC/ODataV4/Company(''CRONUS%20International%20Ltd.'')/TopCustomerOverview');
        ExpectExists('ms_query');
        Expect(Cell('ms_codeunit'), '|');
        ExpectExists('ms_codeunit');
        Expect(Cell('ms_xmlport'), '|');
        ExpectExists('ms_xmlport');
        Expect(Cell('ms_system_table'), '|');
        ExpectExists('ms_system_table');
        Expect(Cell('ms_system_codeunit'), '|');
        ExpectExists('ms_system_codeunit');
        Expect(Cell('ms_card_record'), '|');
        Expect(Cell('ms_card_record_usefilters'), '|');
    end;

    local procedure Expect(Actual: Text; Expected: Text)
    begin
        if Actual <> Expected then
            Error('Expected %1, actual %2', Expected, Actual);
    end;

    /// The cell without its Web part (which holds the server's own web address) and without its exists= note.
    local procedure Cell(Name: Text): Text
    var
        Value: Text;
    begin
        Value := Line(Name);
        if Value.EndsWith(' exists=Yes') then
            Value := CopyStr(Value, 1, StrLen(Value) - StrLen(' exists=Yes'));
        exit(Value.Substring(1, Value.LastIndexOf('|') - 1));
    end;

    local procedure ExpectExists(Name: Text)
    begin
        if not Line(Name).EndsWith(' exists=Yes') then
            Error('The object of cell %1 does not exist', Name);
    end;

    /// The text of the cell after its name and '=': the cells of both cell codeunits, produced once per test run.
    local procedure Line(Name: Text): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        More: Codeunit "LT WSU GetUrl More";
        Lf: Text[1];
        Cr: Text[1];
        Start: Integer;
        Rest: Text;
        Stop: Integer;
    begin
        Lf[1] := 10;
        Cr[1] := 13;
        if Everything = '' then begin
            More.InsertServiceRow();
            Everything := Lf + Cells.All() + More.All();
        end;
        Start := StrPos(Everything, Lf + Name + '=');
        if Start = 0 then
            Error('No cell %1', Name);
        Rest := CopyStr(Everything, Start + StrLen(Name) + 2);
        Stop := StrPos(Rest, Cr);
        if (StrPos(Rest, Lf) > 0) and ((Stop = 0) or (StrPos(Rest, Lf) < Stop)) then
            Stop := StrPos(Rest, Lf);
        if Stop > 0 then
            Rest := CopyStr(Rest, 1, Stop - 1);
        exit(Rest);
    end;
}
