// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-data-type
// Scope: in-scope
// Fixtures used: P94Fixtures.al (tables 73057-73059, xmlports 73060-73063, helper 73071), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Xmlport.FieldDelimiter, FieldSeparator, RecordSeparator, TableSeparator: get and set on an instance, and the effect on a variable text export to an OutStream
// BC versions: 29 (27 and 28 by CI)

codeunit 56395 "LT P94 Xp Delim TableSeparator"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P94 Helper";

    [Test]
    procedure TableSeparator_Variants()
    var
        Xp: XmlPort "LT P94 Csv Two";
        Values: List of [Text];
        V: Text;
        i: Integer;
    begin
        Values.Add('');
        Values.Add('<None>');
        Values.Add('<NewLine>');
        Values.Add('<CR>');
        Values.Add('<LF>');
        Values.Add('<CR/LF>');
        Values.Add('<Tab>');
        Values.Add('#');
        i := 0;
        foreach V in Values do begin
            i += 1;
            Xp.TableSeparator(V);
            Observer.Observe('v' + Format(i), '[' + Xp.TableSeparator() + ']');
        end;
        Observer.Expect('v1', '[]');
        Observer.Expect('v2', '[<None>]');
        Observer.Expect('v3', '[<NewLine>]');
        Observer.Expect('v4', '[<CR>]');
        Observer.Expect('v5', '[<LF>]');
        Observer.Expect('v6', '[<CR/LF>]');
        Observer.Expect('v7', '[<Tab>]');
        Observer.Expect('v8', '[#]');
        Observer.Verify();
    end;
}
