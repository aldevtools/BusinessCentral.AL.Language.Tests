// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: own objects 97400, 97401, 97418, 97419, 97428, 97429 (this file) and 97410-97417 (WsGetUrlCurrent.al)
// Probe (observe only), part 2 of WsGetUrlCurrent.al (al-runner issue 9707): more cells of GetUrl(ClientType::Current, ...) in a
//   web-service session, in the same form name=Current|ODataV4|Web.
//   Cells: page id -1; the empty company with page 0, a page without an id, a report, a query, a table and an xmlport; another
//   company with a page and a report; companies 'Company 2' and 'A%B'; a page id no object has; a List page; a page that a
//   Tenant Web Service row of WebServices.xml publishes; a codeunit that a Tenant Web Service row inserted at run time names;
//   records (unfiltered, not stored, filtered on another value, filtered on a field outside the key, temporary, a RecordRef
//   with UseFilters false and true, a List page and the published page with a record); Microsoft objects of each kind and a
//   Microsoft Card page with a Customer filtered on its "No.".
//   Login: CurrentClientType() and GetUrl(ClientType::Current) in an own OnCompanyOpenCompleted subscriber (codeunit 97418),
//   read back by the web-service call.
//   Service rows: page 1314, query 100 and codeunit 1801 (Microsoft objects with a Web Service row in a fresh tenant, or none), each
//   with the empty company and with 'My Company'; a page that a Tenant Web Service row inserted at run time names (page 97429).
//   Test method: codeunit 97428 is a TestRunner; RunTests of the web service runs the test codeunit 97416 under it, inside the
//   web-service session, and returns each test result.
// How to run: as WsGetUrlCurrent.al (Observe returns these cells after its own); POST <ODataV4 base>/LTWSUGetUrlProbe_RunTests
//   for the test results.
// BC versions: 27, 28, 29

page 97400 "LT WSU List"
{
    PageType = List;
    SourceTable = "LT WSU Row";
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.") { }
            }
        }
    }
}

page 97401 "LT WSU Published Card"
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

page 97429 "LT WSU Inserted Card"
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

codeunit 97418 "LT WSU Store"
{
    SingleInstance = true;

    var
        LoginLines: TextBuilder;
        LoginRaised: Integer;
        TestLines: TextBuilder;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompanyOpenCompleted()
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        Value: Text;
    begin
        LoginRaised += 1;
        if LoginRaised > 1 then
            exit;
        if TryClientType(Value) then
            LoginLines.AppendLine('login_clienttype=' + Value)
        else
            LoginLines.AppendLine('login_clienttype=ERROR ' + GetLastErrorText());
        if TryPlain(Value) then
            LoginLines.AppendLine('login_plain=' + Cells.Norm(Value))
        else
            LoginLines.AppendLine('login_plain=ERROR ' + GetLastErrorText());
        if TryCompany(Value) then
            LoginLines.AppendLine('login_company=' + Cells.Norm(Value))
        else
            LoginLines.AppendLine('login_company=ERROR ' + GetLastErrorText());
        if TryWeb(Value) then
            LoginLines.AppendLine('login_web=' + Cells.Norm(Value))
        else
            LoginLines.AppendLine('login_web=ERROR ' + GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryClientType(var Value: Text)
    begin
        Value := Format(CurrentClientType());
    end;

    [TryFunction]
    local procedure TryPlain(var Value: Text)
    begin
        Value := GetUrl(ClientType::Current);
    end;

    [TryFunction]
    local procedure TryCompany(var Value: Text)
    begin
        Value := GetUrl(ClientType::Current, CompanyName());
    end;

    [TryFunction]
    local procedure TryWeb(var Value: Text)
    begin
        Value := GetUrl(ClientType::Web);
    end;

    procedure Login(): Text
    var
        Lines: TextBuilder;
    begin
        Lines.AppendLine('login_raised=' + Format(LoginRaised));
        Lines.Append(LoginLines.ToText());
        exit(Lines.ToText());
    end;

    procedure Note(Line: Text)
    begin
        TestLines.AppendLine(Line);
    end;

    procedure Tests(): Text
    begin
        exit(TestLines.ToText());
    end;
}

codeunit 97428 "LT WSU Test Runner"
{
    Subtype = TestRunner;
    TestIsolation = Disabled;

    var
        Store: Codeunit "LT WSU Store";

    trigger OnRun()
    begin
        Codeunit.Run(Codeunit::"LT WSU GetUrl Tests");
    end;

    trigger OnAfterTestRun(CodeunitId: Integer; CodeunitName: Text; FunctionName: Text; Permissions: TestPermissions; Success: Boolean)
    begin
        if Success then
            Store.Note('test ' + FunctionName + '=PASS')
        else
            Store.Note('test ' + FunctionName + '=FAIL ' + GetLastErrorText());
    end;
}

codeunit 97419 "LT WSU GetUrl More"
{
    procedure All(): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        Store: Codeunit "LT WSU Store";
        Row: Record "LT WSU Row";
        Lines: TextBuilder;
    begin
        Lines.AppendLine(Store.Login());
        Lines.AppendLine(Cells.Company('company_2', 'Company 2'));
        Lines.AppendLine(Cells.Company('company_percent', 'A%B'));
        Lines.AppendLine(Cells.Object('page_negative', ObjectType::Page, -1));
        Lines.AppendLine(Cells.Object('page_undeclared', ObjectType::Page, 50199));
        Lines.AppendLine(Cells.Object('page_list', ObjectType::Page, Page::"LT WSU List"));
        Lines.AppendLine(Cells.Object('page_published', ObjectType::Page, Page::"LT WSU Published Card"));
        Lines.AppendLine(Cells.Object('codeunit_row_inserted', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl More"));
        Lines.AppendLine(At('empty_company_page_zero', '', ObjectType::Page, 0));
        Lines.AppendLine(Cell('empty_company_page_no_id', GetUrl(ClientType::Current, '', ObjectType::Page),
            GetUrl(ClientType::ODataV4, '', ObjectType::Page), GetUrl(ClientType::Web, '', ObjectType::Page)));
        Lines.AppendLine(At('empty_company_report', '', ObjectType::Report, Report::"LT WSU Report"));
        Lines.AppendLine(At('empty_company_query', '', ObjectType::Query, Query::"LT WSU Query"));
        Lines.AppendLine(At('empty_company_table', '', ObjectType::Table, Database::"LT WSU Row"));
        Lines.AppendLine(At('empty_company_xmlport', '', ObjectType::XmlPort, Xmlport::"LT WSU Xmlport"));
        Lines.AppendLine(At('empty_company_codeunit', '', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Cells"));
        Lines.AppendLine(At('empty_company_published', '', ObjectType::Page, Page::"LT WSU Published Card"));
        Lines.AppendLine(At('other_company_published', 'My Company', ObjectType::Page, Page::"LT WSU Published Card"));
        Lines.AppendLine(At('other_company_query', 'My Company', ObjectType::Query, Query::"LT WSU Query"));
        Lines.AppendLine(At('other_company_table', 'My Company', ObjectType::Table, Database::"LT WSU Row"));
        Lines.AppendLine(At('other_company_codeunit', 'My Company', ObjectType::Codeunit, Codeunit::"LT WSU GetUrl Cells"));
        Lines.AppendLine(At('other_company_xmlport', 'My Company', ObjectType::XmlPort, Xmlport::"LT WSU Xmlport"));
        // Codeunit 1801 and page 1314 are named by rows of the Web Service table of a fresh tenant.
        Lines.AppendLine(Cells.Object('codeunit_web_service_row', ObjectType::Codeunit, 1801));
        Lines.AppendLine(Cells.Object('page_web_service_row', ObjectType::Page, 1314));
        Lines.AppendLine(Cells.Object('page_row_inserted', ObjectType::Page, Page::"LT WSU Inserted Card"));
        Lines.AppendLine(ServiceRows());
        Lines.AppendLine(At('other_company_page', 'My Company', ObjectType::Page, Page::"LT WSU Card"));
        Lines.AppendLine(At('other_company_report', 'My Company', ObjectType::Report, Report::"LT WSU Report"));
        Lines.AppendLine(MicrosoftCells());
        Lines.AppendLine(Records());
        exit(Lines.ToText());
    end;

    /// Inserts the Tenant Web Service row of the codeunit_row_inserted cell (before any cell runs).
    procedure InsertServiceRow()
    var
        Service: Record "Tenant Web Service";
    begin
        Service."Object Type" := Service."Object Type"::Codeunit;
        Service."Object ID" := Codeunit::"LT WSU GetUrl More";
        Service."Service Name" := 'LTWSUGetUrlMore';
        Service.Published := true;
        if Service.Insert() then;
        Clear(Service);
        Service."Object Type" := Service."Object Type"::Page;
        Service."Object ID" := Page::"LT WSU Inserted Card";
        Service."Service Name" := 'LTWSUInsertedCard';
        Service.Published := true;
        if Service.Insert() then;
    end;

    /// Page 1314, query 100 and codeunit 1801 with the empty company and with 'My Company'.
    local procedure ServiceRows(): Text
    var
        Service: Record "Tenant Web Service";
        Lines: TextBuilder;
    begin
        Lines.AppendLine(At('service_row_page_1314_empty_company', '', ObjectType::Page, 1314));
        Lines.AppendLine(At('service_row_page_1314_other_company', 'My Company', ObjectType::Page, 1314));
        Lines.AppendLine(At('service_row_query_100_empty_company', '', ObjectType::Query, 100));
        Lines.AppendLine(At('service_row_query_100_other_company', 'My Company', ObjectType::Query, 100));
        Lines.AppendLine(At('service_row_codeunit_1801_empty_company', '', ObjectType::Codeunit, 1801));
        Lines.AppendLine(At('service_row_codeunit_1801_other_company', 'My Company', ObjectType::Codeunit, 1801));
        Lines.AppendLine(ServiceState('page_1314', Service."Object Type"::Page, 1314));
        Lines.AppendLine(ServiceState('query_100', Service."Object Type"::Query, 100));
        Lines.AppendLine(ServiceState('codeunit_1801', Service."Object Type"::Codeunit, 1801));
        exit(Lines.ToText());
    end;

    /// Not an assert: whether the Web Service and Tenant Web Service tables hold a row of the object, and its name and Published.
    local procedure ServiceState(Name: Text; Kind: Integer; Id: Integer): Text
    var
        Service: Record "Tenant Web Service";
        Result: Text;
    begin
        Service.SetRange("Object Type", Kind);
        Service.SetRange("Object ID", Id);
        if Service.FindSet() then
            repeat
                Result += 'tenant:' + Service."Service Name" + '/' + Format(Service.Published) + ' ';
            until Service.Next() = 0
        else
            Result := 'tenant:none ';
        exit('service_state_' + Name + '=' + Result);
    end;

    local procedure MicrosoftCells(): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        Lines: TextBuilder;
        Ref: RecordRef;
        Key1: FieldRef;
    begin
        Lines.AppendLine('ms_ids=' + MsIds());
        Lines.AppendLine(Ms('ms_table', ObjectType::Table, 18));
        Lines.AppendLine(Ms('ms_page_card', ObjectType::Page, 21));
        Lines.AppendLine(Ms('ms_page_list', ObjectType::Page, 22));
        Lines.AppendLine(Ms('ms_report', ObjectType::Report, 101));
        Lines.AppendLine(Ms('ms_query', ObjectType::Query, 100));
        Lines.AppendLine(Ms('ms_codeunit', ObjectType::Codeunit, 80));
        Lines.AppendLine(Ms('ms_xmlport', ObjectType::XmlPort, 5050));
        Lines.AppendLine(Ms('ms_system_table', ObjectType::Table, Database::Company));
        Lines.AppendLine(Ms('ms_system_codeunit', ObjectType::Codeunit, Codeunit::"Company Triggers"));
        if not Exists(ObjectType::Table, 18) then
            exit(Lines.ToText());
        Ref.Open(18);
        if not Ref.FindFirst() then begin
            Lines.AppendLine('ms_card_record=no customer');
            exit(Lines.ToText());
        end;
        Key1 := Ref.Field(1);
        Key1.SetRange(Key1.Value());
        Lines.AppendLine(Cells.PageRecordRefAt('ms_card_record', 21, Ref, false));
        Lines.AppendLine(Cells.PageRecordRefAt('ms_card_record_usefilters', 21, Ref, true));
        exit(Lines.ToText());
    end;

    local procedure Ms(Name: Text; Kind: ObjectType; Id: Integer): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
    begin
        exit(Cells.Object(Name, Kind, Id) + ' exists=' + Format(Exists(Kind, Id)));
    end;

    local procedure Exists(Kind: ObjectType; Id: Integer): Boolean
    var
        Obj: Record AllObj;
    begin
        case Kind of
            ObjectType::Table:
                Obj.SetRange("Object Type", Obj."Object Type"::Table);
            ObjectType::Page:
                Obj.SetRange("Object Type", Obj."Object Type"::Page);
            ObjectType::Report:
                Obj.SetRange("Object Type", Obj."Object Type"::Report);
            ObjectType::Query:
                Obj.SetRange("Object Type", Obj."Object Type"::Query);
            ObjectType::Codeunit:
                Obj.SetRange("Object Type", Obj."Object Type"::Codeunit);
            ObjectType::XmlPort:
                Obj.SetRange("Object Type", Obj."Object Type"::XMLport);
        end;
        Obj.SetRange("Object ID", Id);
        exit(not Obj.IsEmpty());
    end;

    /// The first object id below 50000 of each kind (to pick Microsoft ids that exist on the server).
    local procedure MsIds(): Text
    var
        Obj: Record AllObj;
        Result: Text;
        Kinds: List of [Integer];
        Kind: Integer;
    begin
        Kinds.Add(Obj."Object Type"::Table);
        Kinds.Add(Obj."Object Type"::Page);
        Kinds.Add(Obj."Object Type"::Report);
        Kinds.Add(Obj."Object Type"::Query);
        Kinds.Add(Obj."Object Type"::Codeunit);
        Kinds.Add(Obj."Object Type"::XMLport);
        foreach Kind in Kinds do begin
            Obj.Reset();
            Obj.SetRange("Object Type", Kind);
            Obj.SetRange("Object ID", 1, 49999);
            if Obj.FindFirst() then
                Result += Format(Obj."Object Type") + ':' + Format(Obj."Object ID") + ' '
            else
                Result += Format(Kind) + ':none ';
        end;
        exit(Result);
    end;

    local procedure Records(): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
        Row: Record "LT WSU Row";
        Temp: Record "LT WSU Row" temporary;
        Ref: RecordRef;
        Lines: TextBuilder;
    begin
        Row."No." := 'WSU1';
        Row.Name := 'One';
        if not Row.Insert() then
            Row.Modify();
        Row."No." := 'WSU2';
        Row.Name := 'Two';
        if not Row.Insert() then
            Row.Modify();

        Clear(Row);
        Row.Get('WSU1');
        Lines.AppendLine(Cells.PageRecordAt('rec_unfiltered', Page::"LT WSU Card", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_unfiltered_usefilters', Page::"LT WSU Card", Row, true, true));

        Clear(Row);
        Row."No." := 'WSU9';
        Lines.AppendLine(Cells.PageRecordAt('rec_not_stored', Page::"LT WSU Card", Row, false, false));
        Row.SetRange("No.", 'WSU9');
        Lines.AppendLine(Cells.PageRecordAt('rec_not_stored_filtered', Page::"LT WSU Card", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_not_stored_usefilters', Page::"LT WSU Card", Row, true, true));

        Clear(Row);
        Row.Get('WSU1');
        Row.SetRange("No.", 'WSU2');
        Lines.AppendLine(Cells.PageRecordAt('rec_other_filter', Page::"LT WSU Card", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_other_filter_usefilters', Page::"LT WSU Card", Row, true, true));

        Clear(Row);
        Row.Get('WSU1');
        Row.SetRange(Name, 'One');
        Lines.AppendLine(Cells.PageRecordAt('rec_filter_name', Page::"LT WSU Card", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_filter_name_usefilters', Page::"LT WSU Card", Row, true, true));

        Clear(Row);
        Row.Get('WSU1');
        Row.SetRange("No.", 'WSU1');
        Lines.AppendLine(Cells.PageRecordAt('rec_list', Page::"LT WSU List", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_list_usefilters', Page::"LT WSU List", Row, true, true));
        Lines.AppendLine(Cells.PageRecordAt('rec_published', Page::"LT WSU Published Card", Row, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_published_usefilters', Page::"LT WSU Published Card", Row, true, true));
        Lines.AppendLine(Cells.PageRecordAt('rec_page_zero', 0, Row, false, false));

        Ref.GetTable(Row);
        Lines.AppendLine(Cells.PageRecordRefAt('rec_ref_usefilters_false', Page::"LT WSU Card", Ref, false));
        Lines.AppendLine(Cells.PageRecordRefAt('rec_ref_usefilters_true', Page::"LT WSU Card", Ref, true));

        Temp."No." := 'WSU1';
        Temp.Insert();
        Temp.SetRange("No.", 'WSU1');
        Lines.AppendLine(Cells.PageRecordAt('rec_temp', Page::"LT WSU Card", Temp, false, false));
        Lines.AppendLine(Cells.PageRecordAt('rec_temp_usefilters', Page::"LT WSU Card", Temp, true, true));
        exit(Lines.ToText());
    end;

    local procedure At(Name: Text; Cmp: Text; Kind: ObjectType; Id: Integer): Text
    begin
        exit(Cell(Name, GetUrl(ClientType::Current, Cmp, Kind, Id), GetUrl(ClientType::ODataV4, Cmp, Kind, Id), GetUrl(ClientType::Web, Cmp, Kind, Id)));
    end;

    local procedure Cell(Name: Text; Current: Text; ODataV4: Text; Web: Text): Text
    var
        Cells: Codeunit "LT WSU GetUrl Cells";
    begin
        exit(Name + '=' + Cells.Norm(Current) + '|' + Cells.Norm(ODataV4) + '|' + Cells.Norm(Web));
    end;
}
