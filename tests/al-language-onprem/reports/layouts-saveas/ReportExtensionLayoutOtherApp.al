// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-report-extension-object
// Scope: in-scope
// Fixtures used: codeunit 98369 and report extensions 98372-98373 below, the log and runner codeunits of ReportExtensionLayoutRequestPage.al;
// layout files in ./xlpr.
// Probe: measured with standalone apps on a local BC 28.5; other BC versions are checked by the corpus CI matrix.
// Facts: the layout properties of an extension of a report of ANOTHER app (Base Application): the layouts it adds to that report, the
// default kind, the SaveAs formats and the request page routes. In the OnPrem app because the request page file names come from
// TemporaryPath. Only the layouts of this app are listed: the Base Application's own layouts differ between BC versions.
// local object: the report extension definitions are under test.
// Not measured: the Base Application's own layout rows; a base report in an own app of the corpus.

reportextension 98372 "XLP x Customer - List" extends "Customer - List"
{
    RDLCLayout = './reports/layouts-saveas/xlpr/x65.rdlc';
    WordLayout = './reports/layouts-saveas/xlpr/x65.docx';
    dataset { modify(Customer) { trigger OnBeforePreDataItem() begin M.A('XItem'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    trigger OnPostReport() begin M.A('XPost'); end;
    var M: Codeunit "XLP RP Log";
}

reportextension 98373 "XLP x Item GTIN Label" extends "Item GTIN Label"
{
    RDLCLayout = './reports/layouts-saveas/xlpr/x60.rdlc';
    dataset { modify(Items) { trigger OnBeforePreDataItem() begin M.A('XItem'); end; } }
    trigger OnPreReport() begin M.A('XPre'); end;
    trigger OnPostReport() begin M.A('XPost'); end;
    var M: Codeunit "XLP RP Log";
}

codeunit 98369 "XLP Other App Layout Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        L: Codeunit "XLP RP Log";
        Mode: Integer;

    local procedure NewFile(): Text
    begin
        exit(TemporaryPath() + DelChr(Format(CreateGuid()), '=', '{}-'));
    end;

    [TryFunction]
    local procedure TryRoute(Id: Integer; Route: Integer)
    var
        TempBlob: Codeunit "Temp Blob";
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS);
        case Route of
            2:
                Report.Execute(Id, '');
            3:
                Report.SaveAs(Id, '', ReportFormat::Xml, OutS);
            4:
                Report.SaveAs(Id, '', ReportFormat::Pdf, OutS);
            5:
                Report.SaveAs(Id, '', ReportFormat::Word, OutS);
            6:
                Report.SaveAs(Id, '', ReportFormat::Excel, OutS);
            7:
                Report.SaveAs(Id, '', ReportFormat::Html, OutS);
        end;
    end;

    local procedure MyLayouts(Id: Integer): Text
    var
        Layout: Record "Report Layout List";
        Me: ModuleInfo;
        Result: Text;
    begin
        NavApp.GetCurrentModuleInfo(Me);
        Layout.SetRange("Report ID", Id);
        Layout.SetRange("Application ID", Me.Id);
        if Layout.FindSet() then
            repeat
                Result += Layout.Name.Replace('./reports/layouts-saveas/xlpr/', '') + ':' + Format(Layout."Layout Format") + ';';
            until Layout.Next() = 0;
        exit(Result);
    end;

    // Default kind, the layouts of this app, then per route 2 to 7 (Execute, SaveAs Xml, Pdf, Word, Excel, Html) ok or the
    // error code and the trigger log.
    local procedure Signature(Id: Integer): Text
    var
        Result: Text;
        Route: Integer;
    begin
        Result := Format(Report.DefaultLayout(Id)) + ' [' + MyLayouts(Id) + '] ';
        Commit();
        for Route := 2 to 7 do begin
            ClearLastError();
            if L.Take() <> '' then;
            if TryRoute(Id, Route) then
                Result += 'ok '
            else
                Result += GetLastErrorCode() + ' ';
            Result += L.Take() + ';';
        end;
        exit(Result);
    end;

    local procedure PageOutcome(Id: Integer; NewMode: Integer): Text
    var
        Result: Text;
    begin
        Mode := NewMode;
        L.SetReport(Id);
        if L.Take() <> '' then;
        Commit();
        ClearLastError();
        if Codeunit.Run(Codeunit::"XLP RP Runner") then
            Result := Format(Mode) + ':ok '
        else
            Result := Format(Mode) + ':' + GetLastErrorCode() + ' ';
        exit(Result + L.Take() + ';');
    end;

    [Test]
    procedure OtherApp_RdlcReport_ExtRdlcAndWord_StaysRdlc()
    begin
        Assert.AreEqual(
          'RDLC [x65.docx:Word;x65.rdlc:RDLC;] ok XPre,XItem,XPost;ok XPre,XItem,XPost;ok XPre,XItem,XPost;ok XPre,XItem,XPost;' +
          'ok XPre,XItem,XPost;ReportUnsupportedFormat ;',
          Signature(Report::"Customer - List"), 'Customer - List');
    end;

    [Test]
    procedure OtherApp_WordReport_ExtRdlc_StaysWord()
    begin
        Assert.AreEqual(
          'Word [x60.rdlc:RDLC;] ok XPre,XItem,XPost;ok XPre,XItem,XPost;ok XPre,XItem,XPost;ok XPre,XItem,XPost;' +
          'ReportUnsupportedFormat ;ok XPre,XItem,XPost;',
          Signature(Report::"Item GTIN Label"), 'Item GTIN Label');
    end;

    [Test]
    [HandlerFunctions('HandleCustomerList')]
    procedure OtherApp_RequestPage_ExtensionTriggersRunOnEverySave()
    var
        Id: Integer;
    begin
        Id := Report::"Customer - List";
        Assert.AreEqual(
          '1:ok XPre,XItem,XPost;2:ok ;4:ok XPre,XItem,XPost;5:ok XPre,XItem,XPost;6:ok XPre,XItem,XPost;',
          PageOutcome(Id, 1) + PageOutcome(Id, 2) + PageOutcome(Id, 4) + PageOutcome(Id, 5) + PageOutcome(Id, 6), 'Customer - List');
    end;

    [RequestPageHandler]
    procedure HandleCustomerList(var RequestPage: TestRequestPage "Customer - List")
    begin
        case Mode of
            1:
                RequestPage.SaveAsXml(NewFile(), NewFile());
            2:
                RequestPage.Cancel().Invoke();
            4:
                RequestPage.SaveAsPdf(NewFile());
            5:
                RequestPage.SaveAsWord(NewFile());
            6:
                RequestPage.SaveAsExcel(NewFile());
        end;
    end;
}
