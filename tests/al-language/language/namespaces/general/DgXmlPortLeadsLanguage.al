// Split from DgXmlPortLeads.al (corpus restructure): the tests of this file that belong to language/namespaces/general.

codeunit 50134 "LT DG XmlPort Leads Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure TryExportText(XmlPortId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Big: BigText;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        ClearLastError();
        if not Xmlport.Export(XmlPortId, OutS) then
            exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        Big.Read(InS);
        Big.GetSubText(Result, 1, Big.Length());
        exit(Result);
    end;

    [Test]
    procedure Item108_NamespaceRules()
    var
        Observer: Codeunit "Probe Observer";
        Item: Record "LT DG Item";
    begin
        Item.DeleteAll();
        Item.Id := 9;
        Item.Insert();
        Observer.Observe('empty_prefix', TryExportText(Xmlport::"LT DG Ns Empty Prefix"));
        Observer.Observe('undeclared', TryExportText(Xmlport::"LT DG Ns Undeclared"));
        Observer.Expect('empty_prefix', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<Root xmlns="urn:microsoft-dynamics-nav/xmlports/x86031">\r\n  <Item>\r\n    <Id>9</Id>\r\n  </Item>\r\n</Root>');
        Observer.Expect('undeclared', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>\r\n<q:Root xmlns:p="urn:lt-dg-p" xmlns:q="q">\r\n  <Item>\r\n    <Id>9</Id>\r\n  </Item>\r\n</q:Root>');
        Observer.Verify();
    end;
}
