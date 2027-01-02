// Excel saves where a selection, or the default rendering layout, names a Word layout.
codeunit 98781 "RX Row Chosen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RX Row Chosen Log";
        Assert: Codeunit Assert;
        Len: Integer;
        Ret: Text;
        Route: Text;

    [Test]
    procedure Both_COWORD_Used()
    begin
        Seed(98774, 'COWORD');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure Both_COWORD_Stmt()
    begin
        Seed(98774, 'COWORD');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure Both_COWORD_VarUsed()
    begin
        Seed(98774, 'COWORD');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure Both_COWORD_File()
    begin
        Seed(98774, 'COWORD');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure Both_COWORD_FileStmt()
    begin
        Seed(98774, 'COWORD');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure Both_COWORD_VarFile()
    begin
        Seed(98774, 'COWORD');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HBoth')]
    procedure Both_COWORD_Req()
    begin
        Seed(98774, 'COWORD');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallBoth(98774), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_TENANT_Used()
    begin
        Seed(98775, 'TENANT');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendR_TENANT_Stmt()
    begin
        Seed(98775, 'TENANT');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_TENANT_VarUsed()
    begin
        Seed(98775, 'TENANT');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendR_TENANT_File()
    begin
        Seed(98775, 'TENANT');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure RendR_TENANT_FileStmt()
    begin
        Seed(98775, 'TENANT');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_TENANT_VarFile()
    begin
        Seed(98775, 'TENANT');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HRendR')]
    procedure RendR_TENANT_Req()
    begin
        Seed(98775, 'TENANT');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_DESIGN_Used()
    begin
        Seed(98775, 'DESIGN');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendR_DESIGN_Stmt()
    begin
        Seed(98775, 'DESIGN');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_DESIGN_VarUsed()
    begin
        Seed(98775, 'DESIGN');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendR_DESIGN_File()
    begin
        Seed(98775, 'DESIGN');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure RendR_DESIGN_FileStmt()
    begin
        Seed(98775, 'DESIGN');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendR_DESIGN_VarFile()
    begin
        Seed(98775, 'DESIGN');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HRendR')]
    procedure RendR_DESIGN_Req()
    begin
        Seed(98775, 'DESIGN');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendR(98775), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendW_DEF_Used()
    begin
        Seed(98776, '');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendW_DEF_Stmt()
    begin
        Seed(98776, '');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendW_DEF_VarUsed()
    begin
        Seed(98776, '');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure RendW_DEF_File()
    begin
        Seed(98776, '');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure RendW_DEF_FileStmt()
    begin
        Seed(98776, '');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure RendW_DEF_VarFile()
    begin
        Seed(98776, '');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HRendW')]
    procedure RendW_DEF_Req()
    begin
        Seed(98776, '');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallRendW(98776), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    local procedure Check(Ok: Boolean; Expected: Text)
    var
        Design: Codeunit "Design-time Report Selection";
        Code: Text;
    begin
        // The held name of a DESIGN cell must not reach a later test.
        Design.SetSelectedLayout('');
        if not Ok then
            Code := GetLastErrorCode();
        Assert.AreEqual(Expected, StrSubstNo('try=%1 ret=%2 len=%3 log=%4 err=%5', Ok, Ret, Len, Log.Get(), Code), 'outcome');
    end;

    [TryFunction]
    local procedure CallBoth(Id: Integer)
    var
        Blob: Codeunit "Temp Blob";
        O: OutStream;
        R: Report "RX Row Both";
        F: Text;
    begin
        Blob.CreateOutStream(O);
        F := TemporaryPath() + 'rxrow98774.xlsx';
        if Exists(F) then
            Erase(F);
        case Route of
            'Used':
                begin
                    Ret := Format(Report.SaveAs(Id, '', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'Stmt':
                begin
                    Report.SaveAs(Id, '', ReportFormat::Excel, O);
                    Len := Blob.Length();
                end;
            'VarUsed':
                begin
                    Ret := Format(R.SaveAs('', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'File':
                Ret := Format(Report.SaveAsExcel(Id, F));
            'FileStmt':
                Report.SaveAsExcel(Id, F);
            'VarFile':
                Ret := Format(R.SaveAsExcel(F));
            'Req':
                Report.RunModal(Id, true);
        end;
        if Route in ['File', 'FileStmt', 'VarFile', 'Req'] then
            FileLen(F);
    end;

    [RequestPageHandler]
    procedure HBoth(var P: TestRequestPage "RX Row Both")
    begin
        Log.Add('handler');
        P.SaveAsExcel(TemporaryPath() + 'rxrow98774.xlsx');
        Log.Add('saved');
    end;

    [TryFunction]
    local procedure CallRendR(Id: Integer)
    var
        Blob: Codeunit "Temp Blob";
        O: OutStream;
        R: Report "RX Row RendR";
        F: Text;
    begin
        Blob.CreateOutStream(O);
        F := TemporaryPath() + 'rxrow98775.xlsx';
        if Exists(F) then
            Erase(F);
        case Route of
            'Used':
                begin
                    Ret := Format(Report.SaveAs(Id, '', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'Stmt':
                begin
                    Report.SaveAs(Id, '', ReportFormat::Excel, O);
                    Len := Blob.Length();
                end;
            'VarUsed':
                begin
                    Ret := Format(R.SaveAs('', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'File':
                Ret := Format(Report.SaveAsExcel(Id, F));
            'FileStmt':
                Report.SaveAsExcel(Id, F);
            'VarFile':
                Ret := Format(R.SaveAsExcel(F));
            'Req':
                Report.RunModal(Id, true);
        end;
        if Route in ['File', 'FileStmt', 'VarFile', 'Req'] then
            FileLen(F);
    end;

    [RequestPageHandler]
    procedure HRendR(var P: TestRequestPage "RX Row RendR")
    begin
        Log.Add('handler');
        P.SaveAsExcel(TemporaryPath() + 'rxrow98775.xlsx');
        Log.Add('saved');
    end;

    [TryFunction]
    local procedure CallRendW(Id: Integer)
    var
        Blob: Codeunit "Temp Blob";
        O: OutStream;
        R: Report "RX Row RendW";
        F: Text;
    begin
        Blob.CreateOutStream(O);
        F := TemporaryPath() + 'rxrow98776.xlsx';
        if Exists(F) then
            Erase(F);
        case Route of
            'Used':
                begin
                    Ret := Format(Report.SaveAs(Id, '', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'Stmt':
                begin
                    Report.SaveAs(Id, '', ReportFormat::Excel, O);
                    Len := Blob.Length();
                end;
            'VarUsed':
                begin
                    Ret := Format(R.SaveAs('', ReportFormat::Excel, O));
                    Len := Blob.Length();
                end;
            'File':
                Ret := Format(Report.SaveAsExcel(Id, F));
            'FileStmt':
                Report.SaveAsExcel(Id, F);
            'VarFile':
                Ret := Format(R.SaveAsExcel(F));
            'Req':
                Report.RunModal(Id, true);
        end;
        if Route in ['File', 'FileStmt', 'VarFile', 'Req'] then
            FileLen(F);
    end;

    [RequestPageHandler]
    procedure HRendW(var P: TestRequestPage "RX Row RendW")
    begin
        Log.Add('handler');
        P.SaveAsExcel(TemporaryPath() + 'rxrow98776.xlsx');
        Log.Add('saved');
    end;

    local procedure FileLen(F: Text)
    var
        Fl: File;
    begin
        if not Exists(F) then
            exit;
        Fl.Open(F);
        Len := Fl.Len();
        Fl.Close();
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
