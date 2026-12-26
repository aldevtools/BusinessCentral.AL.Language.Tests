// Excel saves of a report whose layout is a Word layout and whose rendering or property set declares no Excel one.
codeunit 98780 "RX Row Excel Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "RX Row Excel Log";
        Assert: Codeunit Assert;
        Len: Integer;
        Ret: Text;
        Route: Text;

    [Test]
    procedure W_Used()
    begin
        Seed(98772, '');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure W_Stmt()
    begin
        Seed(98772, '');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure W_VarUsed()
    begin
        Seed(98772, '');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure W_File()
    begin
        Seed(98772, '');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure W_FileStmt()
    begin
        Seed(98772, '');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure W_VarFile()
    begin
        Seed(98772, '');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HW')]
    procedure W_Req()
    begin
        Seed(98772, '');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallW(98772), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure WNone_Used()
    begin
        Seed(98773, '');
        Route := 'Used';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure WNone_Stmt()
    begin
        Seed(98773, '');
        Route := 'Stmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure WNone_VarUsed()
    begin
        Seed(98773, '');
        Route := 'VarUsed';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=Yes ret=No len=0 log=init; err=');
    end;

    [Test]
    procedure WNone_File()
    begin
        Seed(98773, '');
        Route := 'File';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    procedure WNone_FileStmt()
    begin
        Seed(98773, '');
        Route := 'FileStmt';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=No ret=- len=-1 log=init; err=ReportUnsupportedFormat');
    end;

    [Test]
    procedure WNone_VarFile()
    begin
        Seed(98773, '');
        Route := 'VarFile';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=Yes ret=No len=-1 log=init; err=');
    end;

    [Test]
    [HandlerFunctions('HWNone')]
    procedure WNone_Req()
    begin
        Seed(98773, '');
        Route := 'Req';
        Ret := '-';
        Len := -1;
        ClearLastError();
        Log.Reset();
        Check(CallWNone(98773), 'try=No ret=- len=-1 log=init;handler;saved; err=ReportUnsupportedFormat');
    end;

    local procedure Check(Ok: Boolean; Expected: Text)
    var
        Code: Text;
    begin
        if not Ok then
            Code := GetLastErrorCode();
        Assert.AreEqual(Expected, StrSubstNo('try=%1 ret=%2 len=%3 log=%4 err=%5', Ok, Ret, Len, Log.Get(), Code), 'outcome');
    end;

    [TryFunction]
    local procedure CallW(Id: Integer)
    var
        Blob: Codeunit "Temp Blob";
        O: OutStream;
        R: Report "RX Row W";
        F: Text;
    begin
        Blob.CreateOutStream(O);
        F := TemporaryPath() + 'rxrow98772.xlsx';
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
    procedure HW(var P: TestRequestPage "RX Row W")
    begin
        Log.Add('handler');
        P.SaveAsExcel(TemporaryPath() + 'rxrow98772.xlsx');
        Log.Add('saved');
    end;

    [TryFunction]
    local procedure CallWNone(Id: Integer)
    var
        Blob: Codeunit "Temp Blob";
        O: OutStream;
        R: Report "RX Row WNone";
        F: Text;
    begin
        Blob.CreateOutStream(O);
        F := TemporaryPath() + 'rxrow98773.xlsx';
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
    procedure HWNone(var P: TestRequestPage "RX Row WNone")
    begin
        Log.Add('handler');
        P.SaveAsExcel(TemporaryPath() + 'rxrow98773.xlsx');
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
