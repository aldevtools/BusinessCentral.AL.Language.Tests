// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), Temp Blob (Base Application); own tables 78410-78411, codeunit 78405, xmlports 78420 to 78424, test codeunit 78402;
//   writer QX: tables 87560, 87561, 87570, xmlports 87562 to 87568, runner codeunit 87569 (test procedures QX_*)
// Probe: XmlPort properties that Microsoft's Contoso demo-data xmlports use on import: Occurrence = Optional and Required on field attributes
// (missing and present attribute), SourceTableView on a tableelement (import and export), and an empty requestpage section against none
// (Xmlport.Import and Xmlport.Export from code). MinOccurs on a tableelement, FieldValidate and Encoding on import are pinned in
// xmlport/W7XmlPortTests.al, pages/lt-report-page-properties/06-xmlport-fvat.al and xmlport/lt-af-xmlport/AfXmlPortEncoding.al.
// Writer QX (shapes of Microsoft's DemoTool, which builds the company for Microsoft's Legacy tests; own objects with the same AL shape):
//   request page with empty layout { } and actions { } sections, layout only, actions only (static and XmlPort-variable import and export);
//   Format = Xml whose schema root is a table element (one element, row already there, other root name, two roots, empty root, export of
//   0, 1 and 2 rows); a field element whose field relates to Windows Language with Globally Enabled and STX File Exist filters;
//   Format = VariableText with DefaultFieldsValidation = false, text elements (MinOccurs = Zero) that Evaluate(Decimal, Text, 9), short lines.
// BC versions: 27-29

codeunit 56377 "LT AG XP Import General"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Rows(): Text
    var
        Row: Record "LT AG XP Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Format(Row.Id) + ':' + Row.Name + ':' + Format(Row.Active) + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure Seed()
    var
        Row: Record "LT AG XP Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'seed-one';
        Row.Active := true;
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'seed-two';
        Row.Active := false;
        Row.Insert();
    end;

    local procedure RunImport(XmlportId: Integer; Content: Text): Boolean
    var
        Job: Record "LT AG XP Job" temporary;
        OutS: OutStream;
    begin
        Job.Id := XmlportId;
        Job.Insert();
        Job.Content.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Content);
        Job.Modify();
        Commit();
        exit(Codeunit.Run(Codeunit::"LT AG XP Import Runner", Job));
    end;

    local procedure ExportText(XmlportId: Integer): Text
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        TempBlob.CreateOutStream(OutS);
        Xmlport.Export(XmlportId, OutS);
        TempBlob.CreateInStream(InS, TextEncoding::UTF16);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
        exit(Result);
    end;

    local procedure ObserveImport(Name: Text; XmlportId: Integer; Content: Text)
    begin
        Seed();
        Observer.Observe(Name + ' ok', Format(RunImport(XmlportId, Content)));
        if GetLastErrorText() <> '' then begin
            Observer.Observe(Name + ' error', GetLastErrorText());
            Observer.Observe(Name + ' code', GetLastErrorCode());
            ClearLastError();
        end;
        Observer.Observe(Name + ' rows', Rows());
    end;

    [Test]
    procedure TableElement_SourceTableView_Import()
    begin
        ObserveImport('active and inactive', Xmlport::"LT AG XP Source Table View", '<Root><Row><Id>3</Id><Name>three</Name><Active>1</Active></Row><Row><Id>4</Id><Name>four</Name><Active>0</Active></Row></Root>');
        ObserveImport('replace seeded row', Xmlport::"LT AG XP Source Table View", '<Root><Row><Id>1</Id><Name>again</Name><Active>1</Active></Row></Root>');
        Observer.Expect('active and inactive ok', 'Yes');
        Observer.Expect('active and inactive rows', '1:seed-one:Yes,2:seed-two:No,3:three:Yes,4:four:No,');
        Observer.Expect('replace seeded row ok', 'No');
        Observer.Expect('replace seeded row error', 'The record in table LT AG XP Row already exists. Identification fields and values: Id=''1''');
        Observer.Expect('replace seeded row code', 'DB:RecordExists');
        Observer.Expect('replace seeded row rows', '1:seed-one:Yes,2:seed-two:No,');
        Observer.Verify();
    end;

    [Test]
    procedure TableElement_SourceTableView_Export()
    begin
        Seed();
        Observer.Observe('export', ExportText(Xmlport::"LT AG XP Source Table View"));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<Root>|  <Row>|    <Id>1</Id>|    <Name>seed-one</Name>|    <Active>Yes</Active>|  </Row>|</Root>|');
        Observer.Verify();
    end;
}
