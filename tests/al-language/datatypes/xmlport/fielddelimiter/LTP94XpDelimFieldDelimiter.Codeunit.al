// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-data-type
// Scope: in-scope
// Fixtures used: P94Fixtures.al (tables 73057-73059, xmlports 73060-73063, helper 73071), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Xmlport.FieldDelimiter, FieldSeparator, RecordSeparator, TableSeparator: get and set on an instance, and the effect on a variable text export to an OutStream
// BC versions: 29 (27 and 28 by CI)

codeunit 56392 "LT P94 Xp Delim FieldDelimiter"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P94 Helper";

    [Test]
    procedure FieldDelimiter_Variants()
    var
        Xp: XmlPort "LT P94 Csv Plain";
        Values: List of [Text];
        V: Text;
        i: Integer;
    begin
        Values.Add('');
        Values.Add('<None>');
        Values.Add('"');
        Values.Add('''');
        Values.Add('ab');
        Values.Add('<Comma>');
        Values.Add('<Tab>');
        Values.Add('<NewLine>');
        i := 0;
        foreach V in Values do begin
            i += 1;
            Xp.FieldDelimiter(V);
            Observer.Observe('v' + Format(i), '[' + Xp.FieldDelimiter() + ']');
        end;
        Observer.Expect('v1', '[]');
        Observer.Expect('v2', '[<None>]');
        Observer.Expect('v3', '["]');
        Observer.Expect('v4', '['']');
        Observer.Expect('v5', '[ab]');
        Observer.Expect('v6', '[<Comma>]');
        Observer.Expect('v7', '[<Tab>]');
        Observer.Expect('v8', '[<NewLine>]');
        Observer.Verify();
    end;

    [Test]
    procedure InTrigger_SetFieldDelimiter()
    var
        Xp: XmlPort "LT P94 Csv Props Trig";
        Row: Record "LT P94 Blob" temporary;
        OutS: OutStream;
    begin
        Helper.Wipe();
        Helper.Seed();
        Xp.SetMode(2);
        Row.Data.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        Observer.Observe('log', Xp.GetLog());
        Observer.Observe('csv', Helper.ReadBlob(Row, TextEncoding::UTF8));
        Observer.Expect('log', 'delim=[~];sep=[|];rec=[\n];table=[];enc=UTF8;after=[||"|\n|UTF8]');
        Observer.Expect('csv', '');
        Observer.Verify();
    end;
}
