// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), LT Y XP State (75568); own tables 75550-75551, xmlports 75552-75567 and 88570-88571, codeunits 75513 (import runner) and 75514 (tests)
// Probe: observed values; every literal asserted below is what the BC tiers of the corpus matrix produced.
// Facts: XmlPort properties FileName, InlineSchema, UseLax, XmlVersionNo, InherentEntitlements, InherentPermissions; field/text node properties XmlName, NamespacePrefix, Unbound, AutoCalcField, Width;
// table element properties RequestFilterHeading(ML), Unbound, Width. Width out of Integer range, an invalid XmlName and RequestFilterHeading with RequestFilterHeadingML are must-not-compile cases 0814-0825.
// BC versions: 27-29

codeunit 57196 "LT Y XmlP RequestFilterHeading"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Seen: Codeunit "LT Y XP State";

    [Test]
    procedure RequestFilterHeading_XmlPort_Metadata()
    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT Y Helper";
    begin
        Observer.Observe('plain', Helper.Facts(2000000280, 1, 75564, 'UseRequestPage,Direction,Format,InherentPermissions,InherentEntitlements'));
        Observer.Observe('ml', Helper.Facts(2000000280, 1, 75565, 'UseRequestPage,Direction,Format,InherentPermissions,InherentEntitlements'));
        Observer.Observe('inline', Helper.Facts(2000000280, 1, 75552, 'UseRequestPage,Direction,Format,InherentPermissions,InherentEntitlements'));
        Observer.Observe('v11', Helper.Facts(2000000280, 1, 75556, 'UseRequestPage,Direction,Format,InherentPermissions,InherentEntitlements'));
        Observer.Observe('perm', Helper.Facts(2000000280, 1, 75559, 'UseRequestPage,Direction,Format,InherentPermissions,InherentEntitlements'));
        Observer.Expect('plain', 'UseRequestPage=Yes;Direction=Both;Format=Xml;InherentPermissions=;InherentEntitlements=;');
        Observer.Expect('ml', 'UseRequestPage=Yes;Direction=Both;Format=Xml;InherentPermissions=;InherentEntitlements=;');
        Observer.Expect('inline', 'UseRequestPage=No;Direction=Both;Format=Xml;InherentPermissions=;InherentEntitlements=;');
        Observer.Expect('v11', 'UseRequestPage=No;Direction=Both;Format=Xml;InherentPermissions=;InherentEntitlements=;');
        Observer.Expect('perm', 'UseRequestPage=No;Direction=Both;Format=Xml;InherentPermissions=X;InherentEntitlements=X;');
        Observer.Verify();
    end;
}
