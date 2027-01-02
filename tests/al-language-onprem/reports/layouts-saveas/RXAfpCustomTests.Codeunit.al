// How often a column's source and its AutoFormatExpression are evaluated when a layout of Type = Custom renders the save: as the
// default layout, as the layout a selection picks over another default, and with another layout picked over a Custom default
// (al-runner 6924). BC 28.5. The corpus subscriber "Report Layout ByName Capture" renders the Custom layout.
codeunit 98790 "RX Cnt Cus Log"
{
    SingleInstance = true;

    var
        All: TextBuilder;
        Mode: Text;

    procedure Reset(NewMode: Text)
    begin
        All.Clear();
        Mode := NewMode;
    end;

    procedure Get(): Text
    begin
        exit(All.ToText());
    end;

    procedure Src(): Decimal
    var
        A: array[3] of Integer;
        I: Integer;
        T: Text;
        D: Date;
    begin
        All.Append('src;');
        case Mode of
            'IDX':
                if A[I] = 1 then;
            'COPY':
                T := CopyStr('abc', I, 3);
            'DMY':
                begin
                    I := 32;
                    D := DMY2Date(I, 1, 2026);
                end;
            'SRC':
                Error('SRC ERR');
        end;
        exit(2.5);
    end;

    procedure Fmt(): Text
    var
        I: Integer;
        D: Date;
    begin
        All.Append('fmt;');
        case Mode of
            'FMT':
                Error('FMT ERR');
            'FMTDMY':
                begin
                    I := 32;
                    D := DMY2Date(I, 1, 2026);
                end;
        end;
        exit('EUR');
    end;
}

report 98789 "RX Cnt Cus"
{
    UsageCategory = None;
    DefaultRenderingLayout = C;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    rendering
    {
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/layouts-saveas/RXAfpCust.xml'; }
    }

    var
        Log: Codeunit "RX Cnt Cus Log";
}

report 98790 "RX Cnt Cus Def"
{
    UsageCategory = None;
    DefaultRenderingLayout = C;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    rendering
    {
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/layouts-saveas/RXAfpCust.xml'; }
        layout(R) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RxCnt.rdl'; }
    }

    var
        Log: Codeunit "RX Cnt Cus Log";
}

report 98791 "RX Cnt Cus Sel"
{
    UsageCategory = None;
    DefaultRenderingLayout = R;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    rendering
    {
        layout(R) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RxCnt.rdl'; }
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/layouts-saveas/RXAfpCust.xml'; }
    }

    var
        Log: Codeunit "RX Cnt Cus Log";
}

report 98792 "RX Cnt Cus All"
{
    UsageCategory = None;
    DefaultRenderingLayout = C;

    dataset
    {
        dataitem(Head; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            column(Number; Head.Number) { }
            column(ColA; Log.Src()) { AutoFormatType = 1; AutoFormatExpression = Log.Fmt(); }
        }
    }

    rendering
    {
        layout(C) { Type = Custom; MimeType = 'application/xml'; LayoutFile = './reports/layouts-saveas/RXAfpCust.xml'; }
        layout(R) { Type = RDLC; LayoutFile = './reports/layouts-saveas/RxCnt.rdl'; }
        layout(W) { Type = Word; LayoutFile = './reports/layouts-saveas/RXAfpOrder.docx'; }
        layout(E) { Type = Excel; LayoutFile = './reports/layouts-saveas/RXRowExcel.xlsx'; }
    }

    var
        Log: Codeunit "RX Cnt Cus Log";
}

codeunit 98789 "RX Cnt Custom Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RX Cnt Cus Log";
        Assert: Codeunit Assert;
        Route: Text;

    local procedure Seed(Id: Integer; Selection: Text; Mode: Text)
    var
        Company: Record "Report Layout Selection";
        Tenant: Record "Tenant Report Layout Selection";
        Design: Codeunit "Design-time Report Selection";
        App: ModuleInfo;
        Other: Text[250];
    begin
        Design.SetSelectedLayout('');
        Company.SetRange("Report ID", 98789, 98792);
        Company.DeleteAll();
        Tenant.SetRange("Report ID", 98789, 98792);
        Tenant.DeleteAll();
        NavApp.GetCurrentModuleInfo(App);
        if Id = Report::"RX Cnt Cus Sel" then
            Other := 'C'
        else
            Other := 'R';
        case Selection of
            'COWORD', 'CORDLC':
                begin
                    Company.Init();
                    Company."Report ID" := Id;
                    Company."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Company."Company Name"));
                    if Selection = 'COWORD' then
                        Company.Type := Company.Type::"Word (built-in)"
                    else
                        Company.Type := Company.Type::"RDLC (built-in)";
                    Company.Insert();
                end;
            'TENANT', 'TENANTW', 'TENANTE':
                begin
                    if Selection = 'TENANTW' then
                        Other := 'W';
                    if Selection = 'TENANTE' then
                        Other := 'E';
                    Tenant.Init();
                    Tenant."Report ID" := Id;
                    Tenant."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Tenant."Company Name"));
                    Tenant."Layout Name" := Other;
                    Tenant."App ID" := App.Id();
                    Tenant.Insert();
                end;
        end;
        Commit();
        if Selection = 'DESIGN' then
            Design.SetSelectedLayout(Other);
        ClearLastError();
        Log.Reset(Mode);
    end;

    local procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('saved:' + Log.Get());
        exit('failed:' + Log.Get() + ':' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    local procedure Save(Id: Integer; Selection: Text; Format: ReportFormat; Mode: Text): Text
    var
        Blob: Record "RX Cnt Blob" temporary;
        O: OutStream;
        Design: Codeunit "Design-time Report Selection";
        Result: Text;
    begin
        Seed(Id, Selection, Mode);
        Blob.Data.CreateOutStream(O);
        Result := Outcome(Report.SaveAs(Id, '', Format, O));
        Design.SetSelectedLayout('');
        exit(Result);
    end;

    local procedure SaveByVariable(): Text
    var
        Blob: Record "RX Cnt Blob" temporary;
        Rep: Report "RX Cnt Cus";
        O: OutStream;
    begin
        Seed(Report::"RX Cnt Cus", '', '');
        Blob.Data.CreateOutStream(O);
        exit(Outcome(Rep.SaveAs('', ReportFormat::Pdf, O)));
    end;

    [Test]
    procedure Default_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus", '', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure Default_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus", '', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure Default_Html()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus", '', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure Default_Word()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus", '', ReportFormat::Word, ''), 'calls');
    end;

    [Test]
    procedure Default_Excel()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus", '', ReportFormat::Excel, ''), 'calls');
    end;

    [Test]
    procedure Default_Variable_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', SaveByVariable(), 'calls');
    end;

    [Test]
    procedure Default_Xml_SRC_Fails()
    begin
        Assert.AreEqual('failed:src;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Xml, 'SRC'), 'calls');
    end;

    [Test]
    procedure Default_Pdf_SRC_Fails()
    begin
        Assert.AreEqual('failed:src;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Pdf, 'SRC'), 'calls');
    end;

    [Test]
    procedure Default_Html_SRC_Fails()
    begin
        Assert.AreEqual('failed:src;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: SRC ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Html, 'SRC'), 'calls');
    end;

    [Test]
    procedure Default_Xml_FMT_Fails()
    begin
        Assert.AreEqual('failed:src;fmt;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Xml, 'FMT'), 'calls');
    end;

    [Test]
    procedure Default_Pdf_FMT_Fails()
    begin
        Assert.AreEqual('failed:src;fmt;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Pdf, 'FMT'), 'calls');
    end;

    [Test]
    procedure Default_Html_FMT_Fails()
    begin
        Assert.AreEqual('failed:src;fmt;:ReportSourceExpression:The SourceExpr for report control ''ColA'' is not valid. The following error occurred: FMT ERR', Save(Report::"RX Cnt Cus", '', ReportFormat::Html, 'FMT'), 'calls');
    end;

    [Test]
    [HandlerFunctions('HCus')]
    procedure Request_Default_Xml()
    begin
        Seed(Report::"RX Cnt Cus", '', '');
        Route := 'Xml';
        Report.Run(Report::"RX Cnt Cus", true);
        Assert.AreEqual('src;fmt;fmt;src;fmt;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    [HandlerFunctions('HCus')]
    procedure Request_Default_Pdf()
    begin
        Seed(Report::"RX Cnt Cus", '', '');
        Route := 'Pdf';
        Report.Run(Report::"RX Cnt Cus", true);
        Assert.AreEqual('src;fmt;src;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure DefaultOfTwo_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Def", '', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure DefaultOfTwo_Html()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Def", '', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure TenantRdlc_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Def", 'TENANT', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure TenantRdlc_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;fmt;src;fmt;fmt;', Save(Report::"RX Cnt Cus Def", 'TENANT', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure TenantRdlc_Html()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat:The Html output format is not supported by the current report layout format.', Save(Report::"RX Cnt Cus Def", 'TENANT', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure DesignRdlc_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Def", 'DESIGN', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure DesignRdlc_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;fmt;src;fmt;fmt;', Save(Report::"RX Cnt Cus Def", 'DESIGN', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure DesignRdlc_Html()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat:The Html output format is not supported by the current report layout format.', Save(Report::"RX Cnt Cus Def", 'DESIGN', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure CompanyRdlcRow_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Def", 'CORDLC', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure CompanyRdlcRow_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;fmt;src;fmt;fmt;', Save(Report::"RX Cnt Cus Def", 'CORDLC', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure CompanyRdlcRow_Html()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat:The Html output format is not supported by the current report layout format.', Save(Report::"RX Cnt Cus Def", 'CORDLC', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure CompanyWordRow_Pdf()
    begin
        Assert.AreEqual('failed::ReportNoLayout:Report 98790 does not have a layout of type Word.', Save(Report::"RX Cnt Cus Def", 'COWORD', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure CompanyWordRow_Html()
    begin
        Assert.AreEqual('failed::ReportNoLayout:Report 98790 does not have a layout of type Word.', Save(Report::"RX Cnt Cus Def", 'COWORD', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure RdlcDefault_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;fmt;src;fmt;fmt;', Save(Report::"RX Cnt Cus Sel", '', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure TenantCustom_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'TENANT', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure TenantCustom_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'TENANT', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure TenantCustom_Html()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'TENANT', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure TenantCustom_Word()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'TENANT', ReportFormat::Word, ''), 'calls');
    end;

    [Test]
    procedure DesignCustom_Xml()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'DESIGN', ReportFormat::Xml, ''), 'calls');
    end;

    [Test]
    procedure DesignCustom_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'DESIGN', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure DesignCustom_Html()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'DESIGN', ReportFormat::Html, ''), 'calls');
    end;

    [Test]
    procedure DesignCustom_Word()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus Sel", 'DESIGN', ReportFormat::Word, ''), 'calls');
    end;

    [Test]
    [HandlerFunctions('HCusSel')]
    procedure Request_TenantCustom_Xml()
    begin
        Seed(Report::"RX Cnt Cus Sel", 'TENANT', '');
        Route := 'Xml';
        Report.Run(Report::"RX Cnt Cus Sel", true);
        Assert.AreEqual('src;fmt;fmt;src;fmt;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    [HandlerFunctions('HCusSel')]
    procedure Request_TenantCustom_Pdf()
    begin
        Seed(Report::"RX Cnt Cus Sel", 'TENANT', '');
        Route := 'Pdf';
        Report.Run(Report::"RX Cnt Cus Sel", true);
        Assert.AreEqual('src;fmt;src;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure AllKinds_NoSelection_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus All", '', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure AllKinds_CompanyRdlcRow_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;fmt;src;fmt;fmt;', Save(Report::"RX Cnt Cus All", 'CORDLC', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure AllKinds_CompanyWordRow_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus All", 'COWORD', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure AllKinds_TenantWord_Pdf()
    begin
        Assert.AreEqual('saved:src;fmt;src;fmt;', Save(Report::"RX Cnt Cus All", 'TENANTW', ReportFormat::Pdf, ''), 'calls');
    end;

    [Test]
    procedure AllKinds_TenantExcel_Pdf()
    begin
        Assert.AreEqual('failed::ReportUnsupportedFormat:The Pdf output format is not supported by the current report layout format.', Save(Report::"RX Cnt Cus All", 'TENANTE', ReportFormat::Pdf, ''), 'calls');
    end;

    [RequestPageHandler]
    procedure HCus(var P: TestRequestPage "RX Cnt Cus")
    begin
        if Route = 'Xml' then
            P.SaveAsXml(TemporaryPath() + 'c.xml', TemporaryPath() + 'd.xml')
        else
            P.SaveAsPdf(TemporaryPath() + 'c.pdf');
    end;

    [RequestPageHandler]
    procedure HCusSel(var P: TestRequestPage "RX Cnt Cus Sel")
    begin
        if Route = 'Xml' then
            P.SaveAsXml(TemporaryPath() + 'c.xml', TemporaryPath() + 'd.xml')
        else
            P.SaveAsPdf(TemporaryPath() + 'c.pdf');
    end;
}
