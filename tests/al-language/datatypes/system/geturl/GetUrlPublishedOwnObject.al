// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-geturl-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), self-contained objects 71510-71514
// Probe: al-runner issue 10004. GetUrl of a codeunit, page and query that the test itself publishes as a Tenant Web Service, without a
//   record: SOAP, OData, ODataV4 and Api with the session company, an empty and an unknown company; a row not published, republished and
//   deleted; a service name with blanks, punctuation and digits; two and three services of one codeunit and one page. Microsoft's published
//   objects are pinned in tests/al-language-geturl-service-objects.
// Facts: SOAP gives .../WS/<company>/<Codeunit or Page>/<service> for a codeunit and a page and the empty text for a query. OData and
//   ODataV4 give the same ODataV4 address for a page and a query and the empty text for a codeunit. Only a published row counts. Of
//   several published rows of one object the first by service name answers, ignoring case; the order of insert and publish does not count.
// BC versions: 27, 28, 29 (observed equal on 27.5, 28.5 and 29.0)

codeunit 71510 "OC Ws Codeunit"
{
    procedure Ping(): Text
    begin
        exit('ok');
    end;
}

page 71511 "OC Ws Page"
{
    PageType = List;
    SourceTable = "OC Ws Row";
    layout { area(Content) { repeater(R) { field(Id; Rec.Id) { ApplicationArea = All; } } } }
}

table 71512 "OC Ws Row"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
}

query 71513 "OC Ws Query"
{
    elements { dataitem(Row; "OC Ws Row") { column(Id; Id) { } } }
}

codeunit 71514 "OC Ws Url Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Publish(ObjType: Option; ObjId: Integer; Name: Text; IsPublished: Boolean)
    var
        Ws: Record "Tenant Web Service";
    begin
        Ws.Init();
        Ws."Object Type" := ObjType;
        Ws."Object ID" := ObjId;
        Ws."Service Name" := CopyStr(Name, 1, MaxStrLen(Ws."Service Name"));
        Ws.Published := IsPublished;
        Ws.Insert();
    end;

    local procedure Clean()
    var
        Ws: Record "Tenant Web Service";
    begin
        Ws.SetFilter("Service Name", 'OC*');
        Ws.DeleteAll();
    end;

    local procedure Show(R: Text): Text
    var
        At: Integer;
        Rest: Text;
        Slash: Integer;
    begin
        if R = '' then
            exit('<empty>');
        At := StrPos(R, '://');
        if At > 0 then begin
            Rest := CopyStr(R, At + 3);
            Slash := StrPos(Rest, '/');
            Rest := CopyStr(Rest, Slash + 1);
            Slash := StrPos(Rest + '/', '/');
            R := CopyStr(R, 1, At + 2) + '<host>/<instance>' + CopyStr(Rest, Slash);
        end;
        exit(R.Replace(CompanyName().Replace(' ', '%20'), '<company>'));
    end;

    local procedure All(Prefix: Text; ObjType: ObjectType; ObjId: Integer)
    begin
        Observer.Observe(Prefix + ' soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjType, ObjId)));
        Observer.Observe(Prefix + ' soap emptyco', Show(GetUrl(ClientType::SOAP, '', ObjType, ObjId)));
        Observer.Observe(Prefix + ' soap otherco', Show(GetUrl(ClientType::SOAP, 'No Such Co', ObjType, ObjId)));
        Observer.Observe(Prefix + ' odata', Show(GetUrl(ClientType::OData, CompanyName(), ObjType, ObjId)));
        Observer.Observe(Prefix + ' odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjType, ObjId)));
        Observer.Observe(Prefix + ' odatav4 emptyco', Show(GetUrl(ClientType::ODataV4, '', ObjType, ObjId)));
        Observer.Observe(Prefix + ' api', Show(GetUrl(ClientType::Api, CompanyName(), ObjType, ObjId)));
    end;

    [Test]
    procedure Codeunit_Published()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCCodeunitSvc', true);
        All('cu', ObjectType::Codeunit, Codeunit::"OC Ws Codeunit");
        Observer.Observe('cu web', Show(GetUrl(ClientType::Web, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        Observer.Expect('cu soap', 'http://<host>/<instance>/WS/<company>/Codeunit/OCCodeunitSvc');
        Observer.Expect('cu soap emptyco', 'http://<host>/<instance>/WS/Codeunit/OCCodeunitSvc');
        Observer.Expect('cu soap otherco', 'http://<host>/<instance>/WS/No%20Such%20Co/Codeunit/OCCodeunitSvc');
        Observer.Expect('cu odata', '<empty>');
        Observer.Expect('cu odatav4', '<empty>');
        Observer.Expect('cu odatav4 emptyco', '<empty>');
        Observer.Expect('cu api', '<empty>');
        Observer.Expect('cu web', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Codeunit_NotPublished_And_Deleted()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        All('cu norow', ObjectType::Codeunit, Codeunit::"OC Ws Codeunit");
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCCodeunitSvc', false);
        All('cu unpublished', ObjectType::Codeunit, Codeunit::"OC Ws Codeunit");
        Ws.Get(Ws."Object Type"::Codeunit, 'OCCodeunitSvc');
        Ws.Published := true;
        Ws.Modify();
        Observer.Observe('cu republished soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Ws.Delete();
        Observer.Observe('cu deleted soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Observer.Expect('cu norow soap', '<empty>');
        Observer.Expect('cu norow soap emptyco', '<empty>');
        Observer.Expect('cu norow soap otherco', '<empty>');
        Observer.Expect('cu norow odata', '<empty>');
        Observer.Expect('cu norow odatav4', '<empty>');
        Observer.Expect('cu norow odatav4 emptyco', '<empty>');
        Observer.Expect('cu norow api', '<empty>');
        Observer.Expect('cu unpublished soap', '<empty>');
        Observer.Expect('cu unpublished soap emptyco', '<empty>');
        Observer.Expect('cu unpublished soap otherco', '<empty>');
        Observer.Expect('cu unpublished odata', '<empty>');
        Observer.Expect('cu unpublished odatav4', '<empty>');
        Observer.Expect('cu unpublished odatav4 emptyco', '<empty>');
        Observer.Expect('cu unpublished api', '<empty>');
        Observer.Expect('cu republished soap', 'http://<host>/<instance>/WS/<company>/Codeunit/OCCodeunitSvc');
        Observer.Expect('cu deleted soap', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Published()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCPageSvc', true);
        All('page', ObjectType::Page, Page::"OC Ws Page");
        Clean();
        Observer.Expect('page soap', 'http://<host>/<instance>/WS/<company>/Page/OCPageSvc');
        Observer.Expect('page soap emptyco', 'http://<host>/<instance>/WS/Page/OCPageSvc');
        Observer.Expect('page soap otherco', 'http://<host>/<instance>/WS/No%20Such%20Co/Page/OCPageSvc');
        Observer.Expect('page odata', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCPageSvc');
        Observer.Expect('page odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCPageSvc');
        Observer.Expect('page odatav4 emptyco', 'http://<host>/<instance>/ODataV4/OCPageSvc');
        Observer.Expect('page api', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure Query_Published()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        Publish(Ws."Object Type"::Query, Query::"OC Ws Query", 'OCQuerySvc', true);
        All('query', ObjectType::Query, Query::"OC Ws Query");
        Clean();
        Observer.Expect('query soap', '<empty>');
        Observer.Expect('query soap emptyco', '<empty>');
        Observer.Expect('query soap otherco', '<empty>');
        Observer.Expect('query odata', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCQuerySvc');
        Observer.Expect('query odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCQuerySvc');
        Observer.Expect('query odatav4 emptyco', 'http://<host>/<instance>/ODataV4/OCQuerySvc');
        Observer.Expect('query api', '<empty>');
        Observer.Verify();
    end;

    [Test]
    procedure ServiceName_Characters()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OC a_b-c.d &e', true);
        Observer.Observe('chars soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OC a_b-c.d &e', true);
        Observer.Observe('chars odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Ws Page")));
        Observer.Observe('chars soap page', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Ws Page")));
        Clean();
        Observer.Expect('chars soap', 'http://<host>/<instance>/WS/<company>/Codeunit/OC_a_b_c_d__x0026_e');
        Observer.Expect('chars odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OC_a_b_c_d__x0026_e');
        Observer.Expect('chars soap page', 'http://<host>/<instance>/WS/<company>/Page/OC_a_b_c_d__x0026_e');
        Observer.Verify();
    end;

    [Test]
    procedure TwoServices_OfOneCodeunit()
    var
        Ws: Record "Tenant Web Service";
    begin
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCZulu', true);
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCAlpha', true);
        Observer.Observe('two soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCAlpha', false);
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCZulu', true);
        Observer.Observe('two first unpublished soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        Observer.Expect('two soap', 'http://<host>/<instance>/WS/<company>/Codeunit/OCAlpha');
        Observer.Expect('two first unpublished soap', 'http://<host>/<instance>/WS/<company>/Codeunit/OCZulu');
        Observer.Verify();
    end;

    local procedure FirstOfCodeunit(Cell: Text; Names: List of [Text])
    var
        Ws: Record "Tenant Web Service";
        Name: Text;
    begin
        Clean();
        foreach Name in Names do
            Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", Name, true);
        Observer.Observe(Cell, Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
    end;

    local procedure FirstOfPage(Cell: Text; Names: List of [Text])
    var
        Ws: Record "Tenant Web Service";
        Name: Text;
    begin
        Clean();
        foreach Name in Names do
            Publish(Ws."Object Type"::Page, Page::"OC Ws Page", Name, true);
        PageForms(Cell);
        Clean();
    end;

    local procedure PageForms(Cell: Text)
    begin
        Observer.Observe(Cell + ' soap', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Page, Page::"OC Ws Page")));
        Observer.Observe(Cell + ' odata', Show(GetUrl(ClientType::OData, CompanyName(), ObjectType::Page, Page::"OC Ws Page")));
        Observer.Observe(Cell + ' odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Ws Page")));
    end;

    local procedure ExpectPage(Cell: Text; Name: Text)
    begin
        Observer.Expect(Cell + ' soap', 'http://<host>/<instance>/WS/<company>/Page/' + Name);
        Observer.Expect(Cell + ' odata', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/' + Name);
        Observer.Expect(Cell + ' odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/' + Name);
    end;

    local procedure ExpectCodeunit(Cell: Text; Name: Text)
    begin
        Observer.Expect(Cell, 'http://<host>/<instance>/WS/<company>/Codeunit/' + Name);
    end;

    local procedure Names(A: Text; B: Text; C: Text) Result: List of [Text]
    begin
        Result.Add(A);
        if B <> '' then
            Result.Add(B);
        if C <> '' then
            Result.Add(C);
    end;

    [Test]
    procedure SeveralServices_OfOneCodeunit()
    var
        Ws: Record "Tenant Web Service";
    begin
        FirstOfCodeunit('AZ', Names('OCAlpha', 'OCZulu', ''));
        FirstOfCodeunit('MAZ', Names('OCMike', 'OCAlpha', 'OCZulu'));
        FirstOfCodeunit('ZAM', Names('OCZulu', 'OCAlpha', 'OCMike'));
        FirstOfCodeunit('case', Names('OCZeta', 'OCbeta', ''));
        FirstOfCodeunit('case reversed', Names('OCbeta', 'OCZeta', ''));
        FirstOfCodeunit('number', Names('OCSvc2', 'OCSvc10', ''));
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCZulu', false);
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCAlpha', true);
        Ws.Get(Ws."Object Type"::Codeunit, 'OCZulu');
        Ws.Published := true;
        Ws.Modify();
        Observer.Observe('published later', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCAlpha', false);
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCZulu', true);
        Publish(Ws."Object Type"::Codeunit, Codeunit::"OC Ws Codeunit", 'OCMike', true);
        Observer.Observe('first unpublished', Show(GetUrl(ClientType::SOAP, CompanyName(), ObjectType::Codeunit, Codeunit::"OC Ws Codeunit")));
        Clean();
        ExpectCodeunit('AZ', 'OCAlpha');
        ExpectCodeunit('MAZ', 'OCAlpha');
        ExpectCodeunit('ZAM', 'OCAlpha');
        ExpectCodeunit('case', 'OCbeta');
        ExpectCodeunit('case reversed', 'OCbeta');
        ExpectCodeunit('number', 'OCSvc10');
        ExpectCodeunit('published later', 'OCAlpha');
        ExpectCodeunit('first unpublished', 'OCMike');
        Observer.Verify();
    end;

    [Test]
    procedure SeveralServices_OfOnePage()
    var
        Ws: Record "Tenant Web Service";
    begin
        FirstOfPage('AZ', Names('OCAlpha', 'OCZulu', ''));
        FirstOfPage('ZA', Names('OCZulu', 'OCAlpha', ''));
        FirstOfPage('ZAM', Names('OCZulu', 'OCAlpha', 'OCMike'));
        FirstOfPage('case', Names('OCZeta', 'OCbeta', ''));
        FirstOfPage('number', Names('OCSvc2', 'OCSvc10', ''));
        Clean();
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCAlpha', false);
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCZulu', true);
        PageForms('one published');
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCMike', true);
        PageForms('first unpublished');
        Clean();
        ExpectPage('AZ', 'OCAlpha');
        ExpectPage('ZA', 'OCAlpha');
        ExpectPage('ZAM', 'OCAlpha');
        ExpectPage('case', 'OCbeta');
        ExpectPage('number', 'OCSvc10');
        ExpectPage('one published', 'OCZulu');
        ExpectPage('first unpublished', 'OCMike');
        Observer.Verify();
    end;

    [Test]
    procedure SeveralServices_OfOnePage_WithRecord()
    var
        Ws: Record "Tenant Web Service";
        Row: Record "OC Ws Row";
    begin
        Clean();
        Row.Id := 7;
        if Row.Insert() then;
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCZulu', true);
        Publish(Ws."Object Type"::Page, Page::"OC Ws Page", 'OCAlpha', true);
        Observer.Observe('record odatav4', Show(GetUrl(ClientType::ODataV4, CompanyName(), ObjectType::Page, Page::"OC Ws Page", Row)));
        Clean();
        Row.Delete();
        Observer.Expect('record odatav4', 'http://<host>/<instance>/ODataV4/Company(''<company>'')/OCAlpha(7)');
        Observer.Verify();
    end;

    [Test]
    procedure ServiceName_Digits()
    begin
        FirstOfCodeunit('end', Names('OCSvc2024x', '', ''));
        FirstOfCodeunit('after blank', Names('OC 2a', '', ''));
        FirstOfPage('after ampersand', Names('OC&2', '', ''));
        ExpectCodeunit('end', 'OCSvc2024x');
        ExpectCodeunit('after blank', 'OC_2a');
        ExpectPage('after ampersand', 'OC_x0026_2');
        Observer.Verify();
    end;
}
