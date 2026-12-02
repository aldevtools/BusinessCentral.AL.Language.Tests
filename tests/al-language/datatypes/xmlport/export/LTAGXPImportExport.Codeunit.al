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

codeunit 56378 "LT AG XP Import Export"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure QxOutcome(Name: Text; Ok: Boolean)
    begin
        Observer.Observe(Name + ' ok', Format(Ok));
        if GetLastErrorText() <> '' then begin
            Observer.Observe(Name + ' error', GetLastErrorText());
            Observer.Observe(Name + ' code', GetLastErrorCode());
            ClearLastError();
        end;
    end;

    [TryFunction]
    local procedure QxTryExportInstance(XmlportId: Integer; var Result: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        RpLayoutActions: XmlPort "LT QX XP RP Layout Actions";
        RpLayoutOnly: XmlPort "LT QX XP RP Layout Only";
        RpActionsOnly: XmlPort "LT QX XP RP Actions Only";
        RootTable: XmlPort "LT QX XP Root Table";
        RootTablePlain: XmlPort "LT QX XP Root Table Plain";
        OutS: OutStream;
        InS: InStream;
        Line: Text;
        Enc: TextEncoding;
    begin
        Result := '';
        TempBlob.CreateOutStream(OutS);
        Enc := TextEncoding::UTF16;
        case XmlportId of
            Xmlport::"LT QX XP RP Layout Actions":
                begin
                    RpLayoutActions.SetDestination(OutS);
                    RpLayoutActions.Export();
                end;
            Xmlport::"LT QX XP RP Layout Only":
                begin
                    RpLayoutOnly.SetDestination(OutS);
                    RpLayoutOnly.Export();
                end;
            Xmlport::"LT QX XP RP Actions Only":
                begin
                    RpActionsOnly.SetDestination(OutS);
                    RpActionsOnly.Export();
                end;
            Xmlport::"LT QX XP Root Table":
                begin
                    RootTable.SetDestination(OutS);
                    RootTable.Export();
                    Enc := TextEncoding::UTF8;
                end;
            Xmlport::"LT QX XP Root Table Plain":
                begin
                    RootTablePlain.SetDestination(OutS);
                    RootTablePlain.Export();
                end;
        end;
        TempBlob.CreateInStream(InS, Enc);
        while not InS.EOS() do begin
            InS.ReadText(Line);
            Result += Line + '|';
        end;
    end;

    local procedure QxObserveExport(Name: Text; XmlportId: Integer)
    var
        Result: Text;
    begin
        QxOutcome(Name, QxTryExportInstance(XmlportId, Result));
        Observer.Observe(Name + ' text', Result);
    end;

    local procedure QxClearSetup()
    var
        Setup: Record "LT QX XP Setup";
    begin
        Setup.DeleteAll();
        Commit();
    end;

    // Item 2, export: the same ports with no row, one row and two rows.
    [Test]
    procedure QX_RootTableElement_Export()
    var
        Setup: Record "LT QX XP Setup";
    begin
        QxClearSetup();
        QxObserveExport('no row', Xmlport::"LT QX XP Root Table");
        Setup."Primary Key" := '';
        Setup."Starting Year" := 2008;
        Setup."Working Date" := DMY2Date(1, 1, 2008);
        Setup."Company Type" := Setup."Company Type"::VAT;
        Setup."Currency Code" := 'GBP';
        Setup."Data Type" := Setup."Data Type"::Extended;
        Setup.Insert();
        QxObserveExport('one row', Xmlport::"LT QX XP Root Table");
        QxObserveExport('one row plain', Xmlport::"LT QX XP Root Table Plain");
        QxClearSetup();
        Observer.Expect('no row ok', 'Yes');
        Observer.Expect('no row text', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<QxSetup>|  <StartingYear>0</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode />|  <AdditionalCurrency />|  <DataType>Standard</DataType>|</QxSetup>|');
        Observer.Expect('one row ok', 'Yes');
        Observer.Expect('one row text', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|');
        Observer.Expect('one row plain ok', 'Yes');
        Observer.Expect('one row plain text', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|');
        Observer.Verify();
    end;

    // Item 2, export of two rows: the port writes one root element per row (the document has two roots).
    [Test]
    procedure QX_RootTableElement_Export_TwoRows()
    var
        Setup: Record "LT QX XP Setup";
    begin
        QxClearSetup();
        Setup."Starting Year" := 2008;
        Setup."Working Date" := DMY2Date(1, 1, 2008);
        Setup."Company Type" := Setup."Company Type"::VAT;
        Setup."Currency Code" := 'GBP';
        Setup."Data Type" := Setup."Data Type"::Extended;
        Setup.Insert();
        Setup."Primary Key" := 'B';
        Setup.Insert();
        QxObserveExport('two rows', Xmlport::"LT QX XP Root Table");
        QxObserveExport('two rows plain', Xmlport::"LT QX XP Root Table Plain");
        QxClearSetup();
        Observer.Expect('two rows ok', 'Yes');
        Observer.Expect('two rows text', '<?xml version="1.0" encoding="UTF-8" standalone="no"?>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|');
        Observer.Expect('two rows plain ok', 'Yes');
        Observer.Expect('two rows plain text', '<?xml version="1.0" encoding="UTF-16" standalone="no"?>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|<QxSetup>|  <StartingYear>2008</StartingYear>|  <CompanyType>VAT</CompanyType>|  <AdvancedSetup>No</AdvancedSetup>|  <CurrencyCode>GBP</CurrencyCode>|  <AdditionalCurrency />|  <DataType>Extended</DataType>|</QxSetup>|');
        Observer.Verify();
    end;
}
