// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y XP State (75568); own tables 75550-75551, xmlports 75552-75567 and 88570-88571, codeunits 75513 (import runner) and 75514 (tests)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: XmlPort properties FileName, InlineSchema, UseLax, XmlVersionNo, InherentEntitlements, InherentPermissions; field/text node properties XmlName, NamespacePrefix, Unbound, AutoCalcField, Width;
// table element properties RequestFilterHeading(ML), Unbound, Width. Width out of Integer range, an invalid XmlName and RequestFilterHeading with RequestFilterHeadingML are must-not-compile cases 0814-0825.
// BC versions: 27-29

codeunit 57194 "LT Y XmlPort Test XmlVersionNo"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Codeunit "LT Y XP State";

    local procedure Seed()
    var
        Item: Record "LT Y Item";
        Line: Record "LT Y Item Line";
    begin
        Item.DeleteAll();
        Line.DeleteAll();
        Item.Init();
        Item.Id := 1;
        Item.Name := 'one';
        Item.Qty := 5;
        Item.Insert();
        Item.Init();
        Item.Id := 2;
        Item.Name := 'two';
        Item.Qty := 6;
        Item.Insert();
        Line.Id := 1;
        Line.ItemId := 1;
        Line.Insert();
        Line.Id := 2;
        Line.ItemId := 1;
        Line.Insert();
        Line.Id := 3;
        Line.ItemId := 2;
        Line.Insert();
        Commit();
    end;

    local procedure Rows(): Text
    var
        Item: Record "LT Y Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Format(Item.Id) + '/' + Item.Name + '/' + Format(Item.Qty) + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    local procedure ExportText(XmlPortId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlPortId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    [TryFunction]
    local procedure TryExport(XmlPortId: Integer; var Result: Text)
    begin
        Result := ExportText(XmlPortId);
    end;

    local procedure Export(var Observer: Codeunit "Probe Observer"; Name: Text; XmlPortId: Integer)
    var
        Result: Text;
    begin
        if TryExport(XmlPortId, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.Observe(Name, 'error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    local procedure ImportText(XmlPortId: Integer; Xml: Text): Text
    begin
        Seen.Put('import_text', Xml);
        Seen.Put('import_id', Format(XmlPortId));
        Commit();
        if Codeunit.Run(Codeunit::"LT Y XP Import Runner") then
            exit('ok');
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    [Test]
    procedure XmlVersionNo_Export_Declaration()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Export(Observer, 'v10', 75555);
        Export(Observer, 'v11', 75556);
        Export(Observer, 'default', 75554);
        Observer.Observe('import_v11', ImportText(75556, '<?xml version="1.1" encoding="utf-8"?><Root><Item><Id>7</Id><Name>seven</Name></Item></Root>'));
        Observer.Observe('import_v10', ImportText(75555, '<?xml version="1.0" encoding="utf-8"?><Root><Item><Id>8</Id><Name>eight</Name></Item></Root>'));
        Observer.Observe('rows', Rows());
        Observer.Expect('v10', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('v11', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('default', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <Item>|    <Id>1</Id>|    <Name>one</Name>|  </Item>|  <Item>|    <Id>2</Id>|    <Name>two</Name>|  </Item>|</Root>|');
        Observer.Expect('import_v11', 'error:Version number ''1.1'' is invalid. Line 1, position 16.|XmlPortImport:Xml');
        Observer.Expect('import_v10', 'ok');
        Observer.Expect('rows', '1/one/5;2/two/6;8/eight/0;');
        Observer.Verify();
    end;
}
