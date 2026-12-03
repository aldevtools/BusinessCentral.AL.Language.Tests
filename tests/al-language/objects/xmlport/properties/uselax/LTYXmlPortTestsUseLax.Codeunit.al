// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y XP State (75568); own tables 75550-75551, xmlports 75552-75567 and 88570-88571, codeunits 75513 (import runner) and 75514 (tests)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: XmlPort properties FileName, InlineSchema, UseLax, XmlVersionNo, InherentEntitlements, InherentPermissions; field/text node properties XmlName, NamespacePrefix, Unbound, AutoCalcField, Width;
// table element properties RequestFilterHeading(ML), Unbound, Width. Width out of Integer range, an invalid XmlName and RequestFilterHeading with RequestFilterHeadingML are must-not-compile cases 0814-0825.
// BC versions: 27-29

codeunit 57193 "LT Y XmlPort Tests UseLax"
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
    procedure UseLax_Import_AcceptsUnknownElements()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('lax', ImportText(75553, '<Root><Item><Id>7</Id><Name>seven</Name><Unknown>x</Unknown></Item><Other/></Root>'));
        Observer.Observe('rows_lax', Rows());
        Observer.Observe('lax_other_namespace', ImportText(75553, '<Root><Item><Id>6</Id><Name>six</Name><Unknown xmlns="urn:other">x</Unknown></Item></Root>'));
        Observer.Observe('rows_lax_ns', Rows());
        Observer.Observe('strict_other_namespace', ImportText(75554, '<Root><Item><Id>5</Id><Name>five</Name><Unknown xmlns="urn:other">x</Unknown></Item></Root>'));
        Observer.Observe('strict', ImportText(75554, '<Root><Item><Id>8</Id><Name>eight</Name><Unknown>x</Unknown></Item></Root>'));
        Observer.Observe('strict_root', ImportText(75554, '<Root><Item><Id>9</Id><Name>nine</Name></Item><Other/></Root>'));
        Observer.Observe('rows_strict', Rows());
        Observer.Expect('lax', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Unknown''. List of possible elements expected: any element in namespace ''##other''.|XmlPortInvalidXml');
        Observer.Expect('rows_lax', '1/one/5;2/two/6;');
        Observer.Expect('lax_other_namespace', 'ok');
        Observer.Expect('rows_lax_ns', '1/one/5;2/two/6;6/six/0;');
        Observer.Expect('strict_other_namespace', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Unknown'' in namespace ''urn:other''.|XmlPortInvalidXml');
        Observer.Expect('strict', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Unknown''.|XmlPortInvalidXml');
        Observer.Expect('strict_root', 'error:Imported XML cannot validate with the schema: The element ''Root'' has invalid child element ''Other''. List of possible elements expected: ''Item''.|XmlPortInvalidXml');
        Observer.Expect('rows_strict', '1/one/5;2/two/6;6/six/0;');
        Observer.Verify();
    end;
}
