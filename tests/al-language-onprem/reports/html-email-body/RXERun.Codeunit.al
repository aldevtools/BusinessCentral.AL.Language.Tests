// A report column whose source or AutoFormatExpression raises an error, per layout set and layout selection
// (al-runner 6924). Each test seeds its selection, so a held design-time layout name is there for its one save.
// Measured on the 28 series, minor 5. The log: 's' the column source ran, 'f' the format procedure ran, 'd' the
// request page handler returned.
codeunit 98792 "RXE Run"
{
    var
        Log: Codeunit "RXE Log";

    // Selection: '' none, C? a company row, T? a tenant row, D? or U a held design-time name, X* a company row of type
    // Custom Layout.
    procedure Seed(Id: Integer; Selection: Text; Mode: Text)
    var
        Company: Record "Report Layout Selection";
        Tenant: Record "Tenant Report Layout Selection";
        UserLayout: Record "Tenant Report Layout";
        Custom: Record "Custom Report Layout";
        Design: Codeunit "Design-time Report Selection";
        App: ModuleInfo;
    begin
        Design.SetSelectedLayout('');
        Company.SetRange("Report ID", 98793, 98806);
        Company.DeleteAll();
        Tenant.SetRange("Report ID", 98793, 98806);
        Tenant.DeleteAll();
        UserLayout.SetRange("Report ID", 98793, 98806);
        UserLayout.DeleteAll();
        Custom.SetRange("Report ID", 98793, 98806);
        Custom.DeleteAll();
        NavApp.GetCurrentModuleInfo(App);
        case Selection of
            'CW', 'CR':
                begin
                    Company.Init();
                    Company."Report ID" := Id;
                    Company."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Company."Company Name"));
                    if Selection = 'CW' then
                        Company.Type := Company.Type::"Word (built-in)"
                    else
                        Company.Type := Company.Type::"RDLC (built-in)";
                    Company.Insert();
                end;
            'TR', 'TW', 'TE', 'TC':
                begin
                    Tenant.Init();
                    Tenant."Report ID" := Id;
                    Tenant."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Tenant."Company Name"));
                    Tenant."Layout Name" := CopyStr(Selection, 2);
                    Tenant."App ID" := App.Id();
                    Tenant.Insert();
                end;
            'XWORD', 'XRDLC', 'XUNKNOWN', 'XEMPTY':
                begin
                    AddCustomLayout(Id, 'RXEW', Custom.Type::Word, 'W');
                    AddCustomLayout(Id, 'RXER', Custom.Type::RDLC, 'R');
                    Company.Init();
                    Company."Report ID" := Id;
                    Company."Company Name" := CopyStr(CompanyName(), 1, MaxStrLen(Company."Company Name"));
                    Company.Type := Company.Type::"Custom Layout";
                    case Selection of
                        'XWORD':
                            Company."Custom Report Layout Code" := 'RXEW';
                        'XRDLC':
                            Company."Custom Report Layout Code" := 'RXER';
                        'XUNKNOWN':
                            Company."Custom Report Layout Code" := 'RXENONE';
                    end;
                    Company.Insert();
                end;
            'U':
                AddUserLayout(Id);
        end;
        Commit();
        if Selection in ['DR', 'DW', 'DE', 'DC'] then
            Design.SetSelectedLayout(CopyStr(Selection, 2));
        if Selection = 'U' then
            Design.SetSelectedLayout('U1');
        ClearLastError();
        Log.Reset(Mode);
    end;

    procedure Save(Id: Integer; Selection: Text; Format: ReportFormat; Mode: Text): Text
    var
        Blob: Record "RX Cnt Blob" temporary;
        Design: Codeunit "Design-time Report Selection";
        O: OutStream;
        Result: Text;
    begin
        Seed(Id, Selection, Mode);
        Blob.Data.CreateOutStream(O);
        Result := Outcome(Report.SaveAs(Id, '', Format, O));
        Design.SetSelectedLayout('');
        exit(Result);
    end;

    procedure Outcome(Ok: Boolean): Text
    begin
        if Ok then
            exit('saved:' + Log.Get());
        if GetLastErrorCode() in ['ReportNoLayout', 'ReportUnsupportedFormat'] then
            exit('failed:' + Log.Get() + ':' + GetLastErrorCode());
        exit('failed:' + Log.Get() + ':' + GetLastErrorCode() + ':' + GetLastErrorText());
    end;

    // The layout of the same name that report "RXE MC" declares.
    local procedure LayoutBytes(Name: Text; var Blob: Codeunit "Temp Blob")
    var
        List: Record "Report Layout List";
        O: OutStream;
    begin
        List.SetRange("Report ID", Report::"RXE MC");
        List.SetRange(Name, Name);
        List.FindFirst();
        Blob.CreateOutStream(O);
        List.Layout.ExportStream(O);
    end;

    local procedure AddCustomLayout(Id: Integer; NewCode: Code[20]; NewType: Option; Name: Text)
    var
        Custom: Record "Custom Report Layout";
        Blob: Codeunit "Temp Blob";
        I: InStream;
        O: OutStream;
    begin
        LayoutBytes(Name, Blob);
        Blob.CreateInStream(I);
        Custom.Init();
        Custom.Code := NewCode;
        Custom."Report ID" := Id;
        Custom.Type := NewType;
        Custom.Layout.CreateOutStream(O);
        CopyStream(O, I);
        Custom.Insert();
    end;

    local procedure AddUserLayout(Id: Integer)
    var
        UserLayout: Record "Tenant Report Layout";
        Blob: Codeunit "Temp Blob";
        I: InStream;
    begin
        LayoutBytes('U', Blob);
        Blob.CreateInStream(I);
        UserLayout.Init();
        UserLayout."Report ID" := Id;
        UserLayout.Name := 'U1';
        UserLayout."Layout Format" := UserLayout."Layout Format"::Word;
        UserLayout.Layout.ImportStream(I, 'U1');
        UserLayout.Insert();
    end;
}
