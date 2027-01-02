// The row selects the layout an Excel default report renders with; a layout property without a file.
codeunit 98784 "RX Row Default Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RX Row Default Log";
        Assert: Codeunit Assert;
        Len: Integer;
        Ret: Text;
        Route: Text;
        Blob: Codeunit "Temp Blob";
        Out: OutStream;

    [Test]
    procedure ExD_WordRow_Pdf()
    begin
        Start(98782, 'COWORD');
        Assert.IsTrue(Report.SaveAs(98782, '', ReportFormat::Pdf, Out), GetLastErrorText());
        Assert.AreEqual('src;fmt;src;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure ExD_WordRow_Word()
    begin
        Start(98782, 'COWORD');
        Assert.IsTrue(Report.SaveAs(98782, '', ReportFormat::Word, Out), GetLastErrorText());
        Assert.AreEqual('src;fmt;src;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure ExD_RdlcRow_Pdf()
    begin
        Start(98782, 'CORDLC');
        Assert.IsTrue(Report.SaveAs(98782, '', ReportFormat::Pdf, Out), GetLastErrorText());
        Assert.AreEqual('src;fmt;fmt;src;fmt;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure ExD_RdlcRow_Word()
    begin
        Start(98782, 'CORDLC');
        Assert.IsTrue(Report.SaveAs(98782, '', ReportFormat::Word, Out), GetLastErrorText());
        Assert.AreEqual('src;fmt;fmt;src;fmt;fmt;', Log.Get(), 'calls');
    end;

    [Test]
    procedure NoFile_NoRow_Pdf()
    begin
        Start(98783, 'NONE');
        Assert.IsFalse(Report.SaveAs(98783, '', ReportFormat::Pdf, Out), 'saved');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure NoFile_NoRow_Word()
    begin
        Start(98783, 'NONE');
        Assert.IsFalse(Report.SaveAs(98783, '', ReportFormat::Word, Out), 'saved');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure NoFile_NoRow_Html()
    begin
        Start(98783, 'NONE');
        Assert.IsFalse(Report.SaveAs(98783, '', ReportFormat::Html, Out), 'saved');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure NoFile_NoRow_Excel()
    begin
        Start(98783, 'NONE');
        Assert.IsFalse(Report.SaveAs(98783, '', ReportFormat::Excel, Out), 'saved');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
    end;

    [Test]
    procedure NoFile_RdlcRow_RunModal()
    begin
        Start(98783, 'CORDLC');
        asserterror Report.RunModal(98783, false);
        Assert.AreEqual('Report 98783 does not have a layout of type Rdlc.', GetLastErrorText(), 'text');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
    end;

    local procedure Start(Id: Integer; Mode: Text)
    begin
        Seed(Id, Mode);
        ClearLastError();
        Log.Reset();
        Clear(Blob);
        Blob.CreateOutStream(Out);
    end;

    local procedure Seed(Id: Integer; Mode: Text)
    var
        Company: Record "Report Layout Selection";
        Tenant: Record "Tenant Report Layout Selection";
        Design: Codeunit "Design-time Report Selection";
        App: ModuleInfo;
    begin
        Design.SetSelectedLayout('');
        Company.SetRange("Report ID", 98782, 98783);
        Company.DeleteAll();
        Tenant.SetRange("Report ID", 98782, 98783);
        Tenant.DeleteAll();
        NavApp.GetCurrentModuleInfo(App);
        case Mode of
            'COWORD':
                begin
                    Company.Init();
                    Company."Report ID" := Id;
                    Company."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Company."Company Name"));
                    Company.Type := Company.Type::"Word (built-in)";
                    Company.Insert();
                end;
            'CORDLC':
                begin
                    Company.Init();
                    Company."Report ID" := Id;
                    Company."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Company."Company Name"));
                    Company.Type := Company.Type::"RDLC (built-in)";
                    Company.Insert();
                end;
            'TENANT':
                begin
                    Tenant.Init();
                    Tenant."Report ID" := Id;
                    Tenant."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Tenant."Company Name"));
                    Tenant."Layout Name" := 'W';
                    Tenant."App ID" := App.Id();
                    Tenant.Insert();
                end;
            'DESIGN':
                Design.SetSelectedLayout('W');
        end;
        Commit();
    end;
}
