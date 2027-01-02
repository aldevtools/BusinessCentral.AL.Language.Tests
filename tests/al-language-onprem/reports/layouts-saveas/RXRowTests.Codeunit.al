// The company row of "Report Layout Selection" that selects a built-in layout kind the report does not declare.
codeunit 98779 "RX Row Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RX Row Log";
        Assert: Codeunit Assert;
        Len: Integer;
        Ret: Text;
        Route: Text;

    [Test]
    procedure NoL_COWORD_SaveAsPdf()
    begin
        Start(98777, 'COWORD');
        asserterror Report.SaveAsPdf(98777, TemporaryPath() + 'rxrow.pdf');
        CheckNoLayout('Report 98777 does not have a layout of type Word.');
    end;

    [Test]
    procedure NoL_COWORD_Execute()
    begin
        Start(98777, 'COWORD');
        asserterror Report.Execute(98777, '');
        CheckNoLayout('Report 98777 does not have a layout of type Word.');
    end;

    [Test]
    procedure NoL_COWORD_Run()
    begin
        Start(98777, 'COWORD');
        asserterror Report.Run(98777, false);
        CheckNoLayout('Report 98777 does not have a layout of type Word.');
    end;

    [Test]
    procedure NoL_COWORD_SaveAsXml()
    begin
        Start(98777, 'COWORD');
        Report.SaveAsXml(98777, TemporaryPath() + 'rxrow.xml');
        Assert.AreEqual('init;pre;predata;row;src;fmt;row;src;fmt;post;', Log.Get(), 'calls');
    end;

    [Test]
    procedure RpL_COWORD_SaveAsPdf()
    begin
        Start(98778, 'COWORD');
        asserterror Report.SaveAsPdf(98778, TemporaryPath() + 'rxrow.pdf');
        CheckNoLayout('Report 98778 does not have a layout of type Word.');
    end;

    [Test]
    procedure RpL_COWORD_Execute()
    begin
        Start(98778, 'COWORD');
        asserterror Report.Execute(98778, '');
        CheckNoLayout('Report 98778 does not have a layout of type Word.');
    end;

    [Test]
    procedure RpL_COWORD_Run()
    begin
        Start(98778, 'COWORD');
        asserterror Report.Run(98778, false);
        CheckNoLayout('Report 98778 does not have a layout of type Word.');
    end;

    [Test]
    procedure RpL_COWORD_SaveAsXml()
    begin
        Start(98778, 'COWORD');
        Report.SaveAsXml(98778, TemporaryPath() + 'rxrow.xml');
        Assert.AreEqual('init;pre;predata;row;src;fmt;row;src;fmt;post;', Log.Get(), 'calls');
    end;

    [Test]
    procedure NoL_CORDLC_SaveAsPdf()
    begin
        Start(98777, 'CORDLC');
        asserterror Report.SaveAsPdf(98777, TemporaryPath() + 'rxrow.pdf');
        CheckNoLayout('Report 98777 does not have a layout of type Rdlc.');
    end;

    [Test]
    procedure NoL_CORDLC_Execute()
    begin
        Start(98777, 'CORDLC');
        asserterror Report.Execute(98777, '');
        CheckNoLayout('Report 98777 does not have a layout of type Rdlc.');
    end;

    [Test]
    procedure NoL_CORDLC_RunModal()
    begin
        Start(98777, 'CORDLC');
        asserterror Report.RunModal(98777, false);
        CheckNoLayout('Report 98777 does not have a layout of type Rdlc.');
    end;

    [Test]
    procedure NoL_CORDLC_SaveAsXml()
    begin
        Start(98777, 'CORDLC');
        Report.SaveAsXml(98777, TemporaryPath() + 'rxrow.xml');
        Assert.AreEqual('init;pre;predata;row;src;fmt;row;src;fmt;post;', Log.Get(), 'calls');
    end;

    [Test]
    procedure RpL_CORDLC_SaveAsPdf()
    begin
        Start(98778, 'CORDLC');
        Report.SaveAsPdf(98778, TemporaryPath() + 'rxrow.pdf');
        Assert.AreEqual('init;pre;predata;row;src;fmt;fmt;row;src;fmt;fmt;post;', Log.Get(), 'calls');
    end;

    [Test]
    procedure NoL_NONE_SaveAsPdf()
    begin
        Start(98777, 'NONE');
        asserterror Report.SaveAsPdf(98777, TemporaryPath() + 'rxrow.pdf');
        CheckNoLayout('Report 98777 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
    end;

    [Test]
    procedure NoL_NONE_Execute()
    begin
        Start(98777, 'NONE');
        asserterror Report.Execute(98777, '');
        CheckNoLayout('Report 98777 does not have a valid layout. Valid layout types are: Word, RDLC, Excel, and Custom.');
    end;

    local procedure Start(Id: Integer; Mode: Text)
    begin
        Seed(Id, Mode);
        ClearLastError();
        Log.Reset();
    end;

    // The error comes after OnInitReport and before OnPreReport.
    local procedure CheckNoLayout(Expected: Text)
    begin
        Assert.AreEqual(Expected, GetLastErrorText(), 'text');
        Assert.AreEqual('ReportNoLayout', GetLastErrorCode(), 'code');
        Assert.AreEqual('init;', Log.Get(), 'calls');
    end;

    local procedure Seed(Id: Integer; Mode: Text)
    var
        Company: Record "Report Layout Selection";
        Tenant: Record "Tenant Report Layout Selection";
        Design: Codeunit "Design-time Report Selection";
        App: ModuleInfo;
    begin
        Design.SetSelectedLayout('');
        Company.SetRange("Report ID", 98772, 98778);
        Company.DeleteAll();
        Tenant.SetRange("Report ID", 98772, 98778);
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
