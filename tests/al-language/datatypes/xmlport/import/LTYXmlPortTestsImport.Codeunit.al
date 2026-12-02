// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y XP State (75568); own tables 75550-75551, xmlports 75552-75567 and 88570-88571, codeunits 75513 (import runner) and 75514 (tests)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: XmlPort properties FileName, InlineSchema, UseLax, XmlVersionNo, InherentEntitlements, InherentPermissions; field/text node properties XmlName, NamespacePrefix, Unbound, AutoCalcField, Width;
// table element properties RequestFilterHeading(ML), Unbound, Width. Width out of Integer range, an invalid XmlName and RequestFilterHeading with RequestFilterHeadingML are must-not-compile cases 0814-0825.
// BC versions: 27-29

codeunit 57191 "LT Y XmlPort Tests Import"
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
    procedure NodeProperties_Import_NamesPrefixes()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Observer.Observe('import', ImportText(75560, '<Root xmlns:p="urn:lt-y"><Item Ident="11" Total="0" Note="n"><p:Label>eleven</p:Label><Lines>0</Lines></Item></Root>'));
        Observer.Observe('rows', Rows());
        Observer.Observe('import_no_prefix', ImportText(75560, '<Root><Item Ident="12" Total="0" Note=""><Label>twelve</Label><Lines>0</Lines></Item></Root>'));
        Observer.Observe('rows2', Rows());
        Observer.Expect('import', 'ok');
        Observer.Expect('rows', '1/one/5;2/two/6;11/eleven/0;');
        Observer.Expect('import_no_prefix', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Label''. List of possible elements expected: ''Label'' in namespace ''urn:lt-y''.|XmlPortInvalidXml');
        Observer.Expect('rows2', '1/one/5;2/two/6;11/eleven/0;');
        Observer.Verify();
    end;

    // ---- Rec of an xmlport request page with SourceTable, read and written in the xmlport triggers (xmlports 88570, 88571; al-runner issue 5756)

    local procedure ClearRsState()
    begin
        Seen.Put('xp_open', '-');
        Seen.Put('xp_pre_rec', '-');
        Seen.Put('xp_modify_bool', '-');
        Seen.Put('xp_insert', '-');
        Seen.Put('xp_post_rec', '-');
    end;

    local procedure ObserveRsState(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Observe('xp_open', Seen.Get('xp_open'));
        Observer.Observe('xp_pre_rec', Seen.Get('xp_pre_rec'));
        Observer.Observe('xp_modify_bool', Seen.Get('xp_modify_bool'));
        Observer.Observe('xp_insert', Seen.Get('xp_insert'));
        Observer.Observe('xp_post_rec', Seen.Get('xp_post_rec'));
    end;

    [Test]
    procedure RS_XmlPortRequestPageRec_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        ClearRsState();
        Observer.Observe('import', ImportText(88570, '<Root><Rw><Id>7</Id></Rw></Root>'));
        ObserveRsState(Observer);
        Observer.Observe('rows', Rows());
        Observer.Expect('import', 'ok');
        Observer.Expect('xp_open', '-');
        Observer.Expect('xp_pre_rec', '[0/] filters=[] count=2 temporary=No table=LT Y Item');
        Observer.Expect('xp_modify_bool', 'No');
        Observer.Expect('xp_insert', 'Yes');
        Observer.Expect('xp_post_rec', '[50/xp] count=4');
        Observer.Expect('rows', '1/one/5;2/two/6;7//0;50/xp/0;');
        Observer.Verify();
    end;
}
