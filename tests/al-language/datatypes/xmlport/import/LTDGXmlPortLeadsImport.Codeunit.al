// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160), Temp Blob (System Application); own objects in DgXmlPortLeadObjects.al (86020-86029, 86031-86033)
// Facts: corpus issue 671 items 106 to 111: the TableSeparator default between two root tables of a VariableText export
// (microsoft/AL issue 6416); what an empty or undeclared namespace prefix exports (Learn: Namespaces, NamespacePrefix); Boolean export and import text under session language 1031 and 1033 (issue 7243); the SOAP envelope
// xmlport of issue 246 (prefixed text elements with DefaultNamespace and UseDefaultNamespace); an import of a value longer than
// 2048 characters into a text element and into a Text[2048] field (issue 2870); Import from an InStream of a stored Blob and
// from an InStream that was never created (issue 5218).
// BC versions: 27, 28, 29

codeunit 56807 "LT DG XmlPort Leads Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure ImportText(XmlPortId: Integer; Content: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        ClearLastError();
        if Xmlport.Import(XmlPortId, InS) then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure FlagOf(Id: Integer): Text
    var
        Item: Record "LT DG Item";
    begin
        if not Item.Get(Id) then
            exit('none');
        if Item.Flag then
            exit('true');
        exit('false');
    end;

    // One Boolean value through an import: 'true'/'false' (the stored Flag), or the error code.
    local procedure ImportBool(XmlPortId: Integer; Value: Text): Text
    var
        Item: Record "LT DG Item";
        Content: Text;
        Outcome: Text;
    begin
        Item.DeleteAll();
        Commit();
        if XmlPortId = Xmlport::"LT DG Csv Bool" then
            Content := '"1","' + Value + '"'
        else
            Content := '<Root><Item><Id>1</Id><Flag>' + Value + '</Flag></Item></Root>';
        Outcome := ImportText(XmlPortId, Content);
        Commit();
        if Outcome = 'ok' then
            exit(FlagOf(1));
        exit('err ' + GetLastErrorCode());
    end;

    local procedure ImportBoolRow(XmlPortId: Integer): Text
    var
        Values: List of [Text];
        Value: Text;
        Result: Text;
    begin
        Values.AddRange('Yes', 'No', 'Ja', 'Nein', 'true', 'false', '1', '0');
        foreach Value in Values do
            Result += Value + '=' + ImportBool(XmlPortId, Value) + ';';
        exit(Result);
    end;

    [Test]
    procedure Item107_BoolImportByLanguage()
    var
        Observer: Codeunit "Probe Observer";
        OldLanguage: Integer;
    begin
        OldLanguage := GlobalLanguage();
        GlobalLanguage(1033);
        Observer.Observe('legacy_1033', ImportBoolRow(Xmlport::"LT DG Xml Bool Legacy"));
        Observer.Observe('xml_1033', ImportBoolRow(Xmlport::"LT DG Xml Bool Xml"));
        Observer.Observe('csv_1033', ImportBoolRow(Xmlport::"LT DG Csv Bool"));
        Observer.Observe('legacy_1033_ja', ImportText(Xmlport::"LT DG Xml Bool Legacy", '<Root><Item><Id>1</Id><Flag>Ja</Flag></Item></Root>'));
        GlobalLanguage(1031);
        Observer.Observe('legacy_1031', ImportBoolRow(Xmlport::"LT DG Xml Bool Legacy"));
        Observer.Observe('xml_1031', ImportBoolRow(Xmlport::"LT DG Xml Bool Xml"));
        Observer.Observe('csv_1031', ImportBoolRow(Xmlport::"LT DG Csv Bool"));
        Observer.Observe('legacy_1031_yes', ImportText(Xmlport::"LT DG Xml Bool Legacy", '<Root><Item><Id>1</Id><Flag>Yes</Flag></Item></Root>'));
        GlobalLanguage(OldLanguage);
        Observer.Expect('legacy_1033', 'Yes=true;No=false;Ja=err Evaluate;Nein=err Evaluate;true=true;false=false;1=true;0=false;');
        Observer.Expect('xml_1033', 'Yes=err Evaluate;No=err Evaluate;Ja=err Evaluate;Nein=err Evaluate;true=true;false=false;1=true;0=false;');
        Observer.Expect('csv_1033', 'Yes=true;No=false;Ja=err Evaluate;Nein=err Evaluate;true=true;false=false;1=true;0=false;');
        Observer.Expect('legacy_1033_ja', 'error:The value "Ja" can''t be evaluated into type Boolean.|Evaluate');
        Observer.Expect('legacy_1031', 'Yes=err Evaluate;No=err Evaluate;Ja=true;Nein=false;true=true;false=false;1=true;0=false;');
        Observer.Expect('xml_1031', 'Yes=err Evaluate;No=err Evaluate;Ja=err Evaluate;Nein=err Evaluate;true=true;false=false;1=true;0=false;');
        Observer.Expect('csv_1031', 'Yes=err Evaluate;No=err Evaluate;Ja=true;Nein=false;true=true;false=false;1=true;0=false;');
        Observer.Expect('legacy_1031_yes', 'error:Der Wert „Yes“ kann nicht in Typ Boolean ausgewertet werden.|Evaluate');
        Observer.Verify();
    end;

    [Test]
    procedure Item111_ImportFromStoredBlob()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "LT DG Blob";
        Item: Record "LT DG Item";
        Xp: XmlPort "LT DG Xml Bool Xml";
        OutS: OutStream;
        InS: InStream;
    begin
        Item.DeleteAll();
        Row.DeleteAll();
        Row.Id := 1;
        Row.Data.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText('<Root><Item><Id>4</Id><Flag>true</Flag></Item></Root>');
        Row.Insert();
        Clear(Row);
        Row.Get(1);
        Row.CalcFields(Data);
        Row.Data.CreateInStream(InS, TextEncoding::UTF8);
        Xp.SetSource(InS);
        Xp.Import();
        Observer.Observe('flag', FlagOf(4));
        Observer.Expect('flag', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Item111_ImportFromStreamNeverCreated()
    var
        Observer: Codeunit "Probe Observer";
        Xp: XmlPort "LT DG Xml Bool Xml";
        InS: InStream;
    begin
        Xp.SetSource(InS);
        asserterror Xp.Import();
        Observer.ObserveError('instance');
        asserterror Xmlport.Import(Xmlport::"LT DG Xml Bool Xml", InS);
        Observer.ObserveError('static');
        Observer.Expect('instance|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('instance|code', 'NotInitialized');
        Observer.Expect('static|text', 'Microsoft.Dynamics.Nav.Runtime.NavInStream variable not initialized.');
        Observer.Expect('static|code', 'NotInitialized');
        Observer.Verify();
    end;
}
