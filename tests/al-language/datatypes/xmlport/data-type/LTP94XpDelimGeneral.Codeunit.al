// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/xmlport/xmlport-data-type
// Scope: in-scope
// Fixtures used: P94Fixtures.al (tables 73057-73059, xmlports 73060-73063, helper 73071), Probe Observer 69160
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: Xmlport.FieldDelimiter, FieldSeparator, RecordSeparator, TableSeparator: get and set on an instance, and the effect on a variable text export to an OutStream
// BC versions: 29 (27 and 28 by CI)

codeunit 56391 "LT P94 Xp Delim General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Helper: Codeunit "LT P94 Helper";

    [Test]
    procedure Getters_NothingDeclared()
    var
        Xp: XmlPort "LT P94 Csv Plain";
    begin
        Observer.Observe('delimiter', '[' + Xp.FieldDelimiter() + ']');
        Observer.Observe('separator', '[' + Xp.FieldSeparator() + ']');
        Observer.Observe('record', '[' + Xp.RecordSeparator() + ']');
        Observer.Observe('table', '[' + Xp.TableSeparator() + ']');
        Observer.Observe('encoding', Format(Xp.TextEncoding()));
        Observer.Expect('delimiter', '["]');
        Observer.Expect('separator', '[,]');
        Observer.Expect('record', '[\r\n]');
        Observer.Expect('table', '[\r\n\r\n]');
        Observer.Expect('encoding', 'MSDos');
        Observer.Verify();
    end;

    [Test]
    procedure Getters_Declared()
    var
        Xp: XmlPort "LT P94 Csv Declared";
    begin
        Observer.Observe('delimiter', '[' + Xp.FieldDelimiter() + ']');
        Observer.Observe('separator', '[' + Xp.FieldSeparator() + ']');
        Observer.Observe('record', '[' + Xp.RecordSeparator() + ']');
        Observer.Observe('table', '[' + Xp.TableSeparator() + ']');
        Observer.Observe('encoding', Format(Xp.TextEncoding()));
        Observer.Expect('delimiter', '[~]');
        Observer.Expect('separator', '[|]');
        Observer.Expect('record', '[\r\n]');
        Observer.Expect('table', '[]');
        Observer.Expect('encoding', 'UTF8');
        Observer.Verify();
    end;

    [Test]
    procedure Getters_DeclaredTwoTables()
    var
        Xp: XmlPort "LT P94 Csv Two Decl";
    begin
        Observer.Observe('delimiter', '[' + Xp.FieldDelimiter() + ']');
        Observer.Observe('separator', '[' + Xp.FieldSeparator() + ']');
        Observer.Observe('record', '[' + Xp.RecordSeparator() + ']');
        Observer.Observe('table', '[' + Xp.TableSeparator() + ']');
        Observer.Expect('delimiter', '[]');
        Observer.Expect('separator', '[;]');
        Observer.Expect('record', '[\n]');
        Observer.Expect('table', '[#]');
        Observer.Verify();
    end;

    [Test]
    procedure Setters_ReadBack()
    var
        Xp: XmlPort "LT P94 Csv Plain";
    begin
        Xp.FieldDelimiter('~');
        Observer.Observe('delimiter', '[' + Xp.FieldDelimiter() + ']');
        Xp.FieldSeparator(';');
        Observer.Observe('separator', '[' + Xp.FieldSeparator() + ']');
        Xp.RecordSeparator('<LF>');
        Observer.Observe('record', '[' + Xp.RecordSeparator() + ']');
        Xp.TableSeparator('<Space>');
        Observer.Observe('table', '[' + Xp.TableSeparator() + ']');
        Observer.Observe('delimiterStill', '[' + Xp.FieldDelimiter() + ']');
        Observer.Expect('delimiter', '[~]');
        Observer.Expect('separator', '[;]');
        Observer.Expect('record', '[<LF>]');
        Observer.Expect('table', '[<Space>]');
        Observer.Expect('delimiterStill', '[~]');
        Observer.Verify();
    end;

    [Test]
    procedure Setters_OverrideDeclared()
    var
        Xp: XmlPort "LT P94 Csv Declared";
    begin
        Xp.FieldDelimiter('"');
        Xp.FieldSeparator(',');
        Xp.RecordSeparator('<LF>');
        Xp.TableSeparator('<NewLine>');
        Observer.Observe('delimiter', '[' + Xp.FieldDelimiter() + ']');
        Observer.Observe('separator', '[' + Xp.FieldSeparator() + ']');
        Observer.Observe('record', '[' + Xp.RecordSeparator() + ']');
        Observer.Observe('table', '[' + Xp.TableSeparator() + ']');
        Observer.Expect('delimiter', '["]');
        Observer.Expect('separator', '[,]');
        Observer.Expect('record', '[<LF>]');
        Observer.Expect('table', '[<NewLine>]');
        Observer.Verify();
    end;

    [Test]
    procedure Setters_TwoInstancesIndependent()
    var
        A: XmlPort "LT P94 Csv Plain";
        B: XmlPort "LT P94 Csv Plain";
    begin
        A.FieldSeparator(';');
        Observer.Observe('a', '[' + A.FieldSeparator() + ']');
        Observer.Observe('b', '[' + B.FieldSeparator() + ']');
        B := A;
        Observer.Observe('bAfterAssign', '[' + B.FieldSeparator() + ']');
        Clear(A);
        Observer.Observe('aAfterClear', '[' + A.FieldSeparator() + ']');
        Observer.Expect('a', '[;]');
        Observer.Expect('b', '[,]');
        Observer.Expect('bAfterAssign', '[;]');
        Observer.Expect('aAfterClear', '[,]');
        Observer.Verify();
    end;

    [Test]
    procedure InTrigger_SeeDeclaredValues()
    var
        Xp: XmlPort "LT P94 Csv Props Trig";
        Row: Record "LT P94 Blob" temporary;
        OutS: OutStream;
    begin
        Helper.Wipe();
        Helper.Seed();
        Row.Data.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        Observer.Observe('log', Xp.GetLog());
        Observer.Observe('csv', Helper.ReadBlob(Row, TextEncoding::UTF8));
        Observer.Expect('log', 'delim=[~];sep=[|];rec=[\n];table=[];enc=UTF8;after=[||~|\n|UTF8]');
        Observer.Expect('csv', '');
        Observer.Verify();
    end;

    [Test]
    procedure InTrigger_SeeValuesSetOutside()
    var
        Xp: XmlPort "LT P94 Csv Props Trig";
        Row: Record "LT P94 Blob" temporary;
        OutS: OutStream;
    begin
        Helper.Wipe();
        Helper.Seed();
        Xp.FieldSeparator(',');
        Xp.FieldDelimiter('<None>');
        Row.Data.CreateOutStream(OutS);
        Xp.SetDestination(OutS);
        Xp.Export();
        Observer.Observe('log', Xp.GetLog());
        Observer.Observe('csv', Helper.ReadBlob(Row, TextEncoding::UTF8));
        Observer.Expect('log', 'delim=[<None>];sep=[,];rec=[\n];table=[];enc=UTF8;after=[,|<None>|\n|UTF8]');
        Observer.Expect('csv', '');
        Observer.Verify();
    end;
}
