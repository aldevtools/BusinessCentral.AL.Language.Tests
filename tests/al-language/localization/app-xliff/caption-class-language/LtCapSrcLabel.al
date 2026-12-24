// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-working-with-translation-files
// Scope: in-scope
// Fixtures used: table, page and report extension 97700; translation units in the de-DE and nl-NL files
// A Label (global and local) of a table, page and report extension of a Base Application object, by language
// 1033, 1031 (de-DE file), 1043 (nl-NL file), 1036 (no file).
// Probe: written against real BC 28.5 (al-runner issue 11286).
// BC versions: 27.0+

codeunit 97805 "LT CapSrc Label"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Out: Text;

    [Test]
    procedure TableExtension_Label_ByLanguage_Translated()
    begin
        Tab(1033);
        Check('OBS|T=tabext local/tabext global', 'Label_Tab_1033');
        Tab(1031);
        Check('OBS|T=tabext local [DE]/tabext global [DE]', 'Label_Tab_1031');
        Tab(1043);
        Check('OBS|T=tabext local [NL]/tabext global [NL]', 'Label_Tab_1043');
        Tab(1036);
        Check('OBS|T=tabext local/tabext global', 'Label_Tab_1036');
    end;

    [Test]
    procedure PageExtension_Label_ByLanguage_Translated()
    begin
        Page(1033);
        Check('OBS|T=pageext local/pageext global', 'Label_Page_1033');
        Page(1031);
        Check('OBS|T=pageext local [DE]/pageext global [DE]', 'Label_Page_1031');
        Page(1043);
        Check('OBS|T=pageext local [NL]/pageext global [NL]', 'Label_Page_1043');
        Page(1036);
        Check('OBS|T=pageext local/pageext global', 'Label_Page_1036');
    end;

    [Test]
    procedure ReportExtension_Label_ByLanguage_Translated()
    begin
        Rep(1033);
        Check('OBS|T=repext local/repext global', 'Label_Rep_1033');
        Rep(1031);
        Check('OBS|T=repext local [DE]/repext global [DE]', 'Label_Rep_1031');
        Rep(1043);
        Check('OBS|T=repext local [NL]/repext global [NL]', 'Label_Rep_1043');
        Rep(1036);
        Check('OBS|T=repext local/repext global', 'Label_Rep_1036');
    end;

    local procedure Tab(L: Integer)
    var
        O: Record Microsoft.Foundation.Shipping."Shipment Method";
    begin
        GlobalLanguage(L);
        Out := 'OBS|T=' + O.LTCapSrcLabels();
        GlobalLanguage(1033);
    end;

    local procedure Page(L: Integer)
    var
        O: Page "Shipment Methods";
    begin
        GlobalLanguage(L);
        Out := 'OBS|T=' + O.LTCapSrcLabels();
        GlobalLanguage(1033);
    end;

    local procedure Rep(L: Integer)
    var
        O: Report "Standard Sales - Invoice";
    begin
        GlobalLanguage(L);
        Out := 'OBS|T=' + O.LTCapSrcLabels();
        GlobalLanguage(1033);
    end;

    local procedure Check(Expected: Text; Cell: Text)
    var
        Assert: Codeunit Assert;
    begin
        GlobalLanguage(1033);
        Assert.AreEqual(Expected, DelChr(Out, '>', ' '), Cell);
    end;
}
