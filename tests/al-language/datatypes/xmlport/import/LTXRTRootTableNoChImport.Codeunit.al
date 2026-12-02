// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); table "LT Y68 XP Parent" (93656) and log codeunit "LT Y68 XP Log" (93661) from Y68XmlPortShapes.al;
//   own xmlports 75062-75068, test codeunit 75070
// local object: the schemas of the ports are what is under test
// Probe (observe only): al-runner issue 7396. An xmlport (Format = Xml) whose whole schema is one table element at the root with no child
//   elements: with a namespace prefix (the reported shape), plain, with a default namespace, with MaxOccurs = Once, with MinOccurs = Zero,
//   with table triggers that log, and with one field attribute as the only content (control). Export with 0, 1 and 2 rows in the table,
//   with a record filtered to one row handed to Xmlport.Export, and import of a document that is one empty root element.
//   Each observation is the return value and the exact exported text (lines joined with |), or the error text and code.
// BC versions: 27, 28, 29

codeunit 57187 "LT XRT Root Table No Ch Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT Y68 XP Log";

    local procedure Clean()
    var
        P: Record "LT Y68 XP Parent";
    begin
        P.DeleteAll();
        Log.Take();
        ClearLastError();
    end;

    [TryFunction]
    local procedure TryImport(XmlportId: Integer; Content: Text; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
        Ok := Xmlport.Import(XmlportId, InS);
        Result := 'returned ' + Format(Ok);
    end;

    local procedure Rows() Result: Text
    var
        P: Record "LT Y68 XP Parent";
    begin
        if P.FindSet() then
            repeat
                Result += '[' + P."No." + '|' + P.Name + ']';
            until P.Next() = 0;
    end;

    local procedure ObserveImport(var Observer: Codeunit "Probe Observer"; Name: Text; XmlportId: Integer; Content: Text)
    var
        Result: Text;
    begin
        Clean();
        if TryImport(XmlportId, Content, Result) then
            Observer.Observe(Name, Result)
        else
            Observer.ObserveError(Name);
        Observer.Observe(Name + ' rows', Rows());
    end;

    [Test]
    procedure RootTableNoChildren_Import()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, 'plain empty root', Xmlport::"LT XRT Plain", '<MyRequest />');
        ObserveImport(Observer, 'plain root with text', Xmlport::"LT XRT Plain", '<MyRequest>x</MyRequest>');
        ObserveImport(Observer, 'plain other root name', Xmlport::"LT XRT Plain", '<Other />');
        Observer.Expect('plain empty root', 'returned No');
        Observer.Expect('plain empty root rows', '');
        Observer.Expect('plain root with text', 'returned No');
        Observer.Expect('plain root with text rows', '');
        Observer.Expect('plain other root name', 'returned No');
        Observer.Expect('plain other root name rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure RootTableNoChildren_Import_Namespaces()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, 'prefix empty root', Xmlport::"LT XRT Prefix", '<v1:MyRequest xmlns:v1="http://example.com/v1" />');
        ObserveImport(Observer, 'prefix root without namespace', Xmlport::"LT XRT Prefix", '<MyRequest />');
        ObserveImport(Observer, 'default namespace empty root', Xmlport::"LT XRT Default Ns", '<MyRequest xmlns="http://example.com/default" />');
        Observer.Expect('prefix empty root', 'returned No');
        Observer.Expect('prefix empty root rows', '');
        Observer.Expect('prefix root without namespace', 'returned No');
        Observer.Expect('prefix root without namespace rows', '');
        Observer.Expect('default namespace empty root', 'returned No');
        Observer.Expect('default namespace empty root rows', '');
        Observer.Verify();
    end;

    [Test]
    procedure RootTableNoChildren_Import_MinZeroTriggersAttribute()
    var
        Observer: Codeunit "Probe Observer";
    begin
        ObserveImport(Observer, 'min zero empty root', Xmlport::"LT XRT Min Zero", '<MyRequest />');
        ObserveImport(Observer, 'triggers empty root', Xmlport::"LT XRT Triggers", '<MyRequest />');
        Observer.Observe('triggers import log', Log.Take());
        ObserveImport(Observer, 'attribute root', Xmlport::"LT XRT Attribute", '<MyRequest No="A1" />');
        Observer.Expect('min zero empty root', 'returned No');
        Observer.Expect('min zero empty root rows', '');
        Observer.Expect('triggers empty root', 'returned No');
        Observer.Expect('triggers empty root rows', '');
        Observer.Expect('triggers import log', '');
        Observer.Expect('attribute root', 'returned No');
        Observer.Expect('attribute root rows', '');
        Observer.Verify();
    end;
}
