// A request page that refuses its close: what the run of a processing-only report sees, and what Report.RunRequestPage returns.
// Each test starts the report once inside asserterror, raises 'done' after the call, and compares the whole log: the
// triggers, the returned parameters text, the rows that stayed after that error, and the session language. Fixtures and the
// forms are in QclRunFixtures.al. A report extension's callee that writes true is the last group.
codeunit 99871 "QCL Run Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL R State";
        Rep: Integer;
        Form: Text;

    local procedure Cell(ReportId: Integer; Mode: Text; NewForm: Text; NewPath: Text; Expected: Text)
    var
        Row: Record "QCL R Row";
        Written: Record "QCL R Written";
    begin
        Rep := ReportId;
        Form := NewForm;
        State.Start(Mode, NewPath);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'A';
        Row.Insert();
        Written.DeleteAll();
        Commit();
        GlobalLanguage(1033);
        ClearLastError();
        asserterror Call();
        State.Add('END=' + GetLastErrorText());
        State.Add('stayed=' + Format(Written.Count()));
        State.Add('G=' + Format(GlobalLanguage()) + ' F=' + Format(1234.5));
        Written.DeleteAll();
        Row.DeleteAll();
        Commit();
        Assert.AreEqual(Expected, State.Log(), 'log');
    end;

    local procedure Call()
    var
        Main: Report "QCL R Main";
        WSnapshot: Report "QCL R Write Snapshot";
        Written: Record "QCL R Written";
        Params: Text;
    begin
        if State.GetMode() = 'varlang' then
            Main.Language := 1031;
        case Form of
            'rrp':
                Params := Report.RunRequestPage(Rep);
            'run':
                Report.Run(Rep);
            'vrrp':
                case Rep of
                    Report::"QCL R Main":
                        Params := Main.RunRequestPage();
                    Report::"QCL R Write Snapshot":
                        Params := WSnapshot.RunRequestPage();
                end;
            'vrun':
                Main.Run();
        end;
        State.Add('ran err=' + GetLastErrorCode());
        Params := Params.Replace('<?xml version="1.0" standalone="yes"?><ReportParameters name=', 'X ');
        Params := Params.Replace('<DataItems><DataItem name="Row">VERSION(1) ', '<DI ').Replace('</DataItem></DataItems>', '>');
        State.Add('P=' + Params.Replace('</ReportParameters>', ''));
        State.Add('in=' + Format(Written.Count()) + ' G=' + Format(GlobalLanguage()) + ' F=' + Format(1234.5) + ' VL=' + Format(Main.Language()));
        Error('done');
    end;

    [RequestPageHandler]
    procedure HMain(var RP: TestRequestPage "QCL R Main")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if State.GetPath() = 'ok' then
            RP.OK().Invoke();
        if State.GetPath() = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [RequestPageHandler]
    procedure HRegion(var RP: TestRequestPage "QCL R Region")
    begin
        State.Add('h');
    end;

    [RequestPageHandler]
    procedure HNone(var RP: TestRequestPage "QCL R Write None")
    begin
        State.Add('h');
    end;

    [RequestPageHandler]
    procedure HUpdate(var RP: TestRequestPage "QCL R Write Update")
    begin
        State.Add('h');
    end;

    [RequestPageHandler]
    procedure HNoLocks(var RP: TestRequestPage "QCL R Write NoLocks")
    begin
        State.Add('h');
    end;

    [RequestPageHandler]
    procedure HSnapshot(var RP: TestRequestPage "QCL R Write Snapshot")
    begin
        State.Add('h');
    end;

    [RequestPageHandler]
    procedure HExt(var RP: TestRequestPage "QCL R Ext Base")
    begin
        State.Add('h');
        RP.ChoiceCtl.SetValue('a');
        if State.GetPath() = 'ok' then
            RP.OK().Invoke();
        if State.GetPath() = 'cancel' then
            RP.Cancel().Invoke();
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Base_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'base', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Base_Params_OK()
    begin
        Cell(Report::"QCL R Main", 'base', 'rrp', 'ok', 'Init;h;Q OK;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Base_Params_Cancel()
    begin
        Cell(Report::"QCL R Main", 'base', 'rrp', 'cancel', 'Init;h;Q Cancel;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Base_VarParams_Leave()
    begin
        Cell(Report::"QCL R Main", 'base', 'vrrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Base_Run_Leave()
    begin
        Cell(Report::"QCL R Main", 'base', 'run', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure VarLang_VarParams_Leave()
    begin
        Cell(Report::"QCL R Main", 'varlang', 'vrrp', 'leave', 'Init;h;Q Cancel;Pre=a;Pre0[1,234.5 12/31/26 G=1033 R=1031 FR=];Pre1[1,234.5 12/31/26 G=1033 R=1031 FR=];PreItem f= k=Id;PreItem[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec1;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec2;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];PostItem;Post=a;Post[1,234.5 12/31/26 G=1033 R=1031 FR=];ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;in=0 G=1033 F=1,234.5 VL=1031;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure VarLang_VarRun_Leave()
    begin
        Cell(Report::"QCL R Main", 'varlang', 'vrun', 'leave', 'Init;h;Q Cancel;Pre=a;Pre0[1,234.5 12/31/26 G=1033 R=1031 FR=];Pre1[1,234.5 12/31/26 G=1033 R=1031 FR=];PreItem f= k=Id;PreItem[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec1;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec2;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];PostItem;Post=a;Post[1,234.5 12/31/26 G=1033 R=1031 FR=];ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure CurrLang_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'currlang', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;Pre0[1,234.5 12/31/26 G=1033 R=1033 FR=];Pre1[1,234.5 12/31/26 G=1033 R=1031 FR=];PreItem f= k=Id;PreItem[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec1;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec2;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];PostItem;Post=a;Post[1,234.5 12/31/26 G=1033 R=1031 FR=];ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure CurrLang_VarParams_Leave()
    begin
        Cell(Report::"QCL R Main", 'currlang', 'vrrp', 'leave', 'Init;h;Q Cancel;Pre=a;Pre0[1,234.5 12/31/26 G=1033 R=1033 FR=];Pre1[1,234.5 12/31/26 G=1033 R=1031 FR=];PreItem f= k=Id;PreItem[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec1;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];Rec2;Rec[1,234.5 12/31/26 G=1033 R=1031 FR=];PostItem;Post=a;Post[1,234.5 12/31/26 G=1033 R=1031 FR=];ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;in=0 G=1033 F=1,234.5 VL=1031;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure CurrRegion_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'currregion', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;Pre0[1,234.5 12/31/26 G=1033 R=1033 FR=];Pre1[1.234,5 31.12.26 G=1033 R=1033 FR=de-DE];PreItem f= k=Id;PreItem[1.234,5 31.12.26 G=1033 R=1033 FR=de-DE];Rec1;Rec[1.234,5 31.12.26 G=1033 R=1033 FR=de-DE];Rec2;Rec[1.234,5 31.12.26 G=1033 R=1033 FR=de-DE];PostItem;Post=a;Post[1.234,5 31.12.26 G=1033 R=1033 FR=de-DE];ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HRegion')]
    procedure Region_Params_Leave()
    begin
        Cell(Report::"QCL R Region", 'region', 'rrp', 'leave', 'Init[1,234.5 12/31/26 G=1033];h;Q Cancel[1.234,5 31.12.26 G=1033];Pre[1.234,5 31.12.26 G=1033 FR=de-DE];Post[1.234,5 31.12.26 G=1033];ran err=FormCloseNotAllowed;P=X "QCL R Region" id="99871" />;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HRegion')]
    procedure Region_Run_Leave()
    begin
        Cell(Report::"QCL R Region", 'region', 'run', 'leave', 'Init[1,234.5 12/31/26 G=1033];h;Q Cancel[1.234,5 31.12.26 G=1033];Pre[1.234,5 31.12.26 G=1033 FR=de-DE];Post[1.234,5 31.12.26 G=1033];ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Skip_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'skip', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;skip1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Break_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'break', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;break2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Quit_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'quit', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;quit2;ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Quit_VarParams_Leave()
    begin
        Cell(Report::"QCL R Main", 'quit', 'vrrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;quit2;ran err=FormCloseNotAllowed;P=;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure QuitPre_Params_Leave()
    begin
        Cell(Report::"QCL R Main", 'quitpre', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;quitpre;ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Quit_Run_Leave()
    begin
        Cell(Report::"QCL R Main", 'quit', 'run', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;quit2;ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HNone')]
    procedure Write_NoType_Params()
    begin
        Cell(Report::"QCL R Write None", 'w', 'rrp', 'leave', 'h;Q Cancel;Pre;wrote;ran err=FormCloseNotAllowed;P=X "QCL R Write None" id="99872" />;Init;in=1 G=1033 F=1,234.5 VL=-1;END=done;stayed=1;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HUpdate')]
    procedure Write_Update_Params()
    begin
        Cell(Report::"QCL R Write Update", 'w', 'rrp', 'leave', 'h;Q Cancel;Pre;wrote;ran err=FormCloseNotAllowed;P=X "QCL R Write Update" id="99873" />;Init;in=1 G=1033 F=1,234.5 VL=-1;END=done;stayed=1;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HNoLocks')]
    procedure Write_NoLocks_Params()
    begin
        Cell(Report::"QCL R Write NoLocks", 'w', 'rrp', 'leave', 'h;Q Cancel;Pre;wrote;ran err=FormCloseNotAllowed;P=X "QCL R Write NoLocks" id="99874" />;Init;in=1 G=1033 F=1,234.5 VL=-1;END=done;stayed=1;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HSnapshot')]
    procedure Write_Snapshot_Params()
    begin
        Cell(Report::"QCL R Write Snapshot", 'w', 'rrp', 'leave', 'h;Q Cancel;Pre;END=Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HSnapshot')]
    procedure Write_Snapshot_VarParams()
    begin
        Cell(Report::"QCL R Write Snapshot", 'w', 'vrrp', 'leave', 'h;Q Cancel;Pre;END=Write operations in the database (INSERT, DELETE, and MODIFY) are not allowed for the selected transaction type.;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Group0_PreReport()
    begin
        Cell(Report::"QCL R Main", 'fg0-pre', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Group0_PreDataItem()
    begin
        Cell(Report::"QCL R Main", 'fg0-item', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1) WHERE(Field1=1(1))>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Group0_PostReport()
    begin
        Cell(Report::"QCL R Main", 'fg0-post', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1) WHERE(Field1=1(1))>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Group2_PreDataItem()
    begin
        Cell(Report::"QCL R Main", 'fg2-item', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Group2_PostReport()
    begin
        Cell(Report::"QCL R Main", 'fg2-post', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Key_PreReport()
    begin
        Cell(Report::"QCL R Main", 'key-pre', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Key_PreReport_Run()
    begin
        Cell(Report::"QCL R Main", 'key-pre', 'run', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Key_PreDataItem()
    begin
        Cell(Report::"QCL R Main", 'key-item', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec2;Rec1;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field2)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_Key_PostReport()
    begin
        Cell(Report::"QCL R Main", 'key-post', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field2)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure View_CloseTrigger()
    begin
        Cell(Report::"QCL R Main", 'closerange', 'rrp', 'leave', 'Init;h;Q Cancel;Pre=a;PreItem f=Id: 2 k=Id;Rec2;PostItem;Post=a;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1) WHERE(Field1=1(2))>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HMain')]
    procedure Option_ChangedInRun()
    begin
        Cell(Report::"QCL R Main", 'choicepre', 'rrp', 'ok', 'Init;h;Q OK;Q Cancel;Pre=a;PreItem f= k=Id;Rec1;Rec2;PostItem;Post=changed;ran err=FormCloseNotAllowed;P=X "QCL R Main" id="99870"><DI SORTING(Field1)>;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure ExtGiveTrue_OK()
    begin
        Cell(Report::"QCL R Ext Base", 'base', 'run', 'ok', 'h;Q OK;got=Yes;Pre=a;ran err=;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure ExtGiveTrue_Cancel()
    begin
        Cell(Report::"QCL R Ext Base", 'base', 'run', 'cancel', 'h;Q Cancel;got=Yes;ran err=;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;

    [Test]
    [HandlerFunctions('HExt')]
    procedure ExtGiveTrue_Leave()
    begin
        Cell(Report::"QCL R Ext Base", 'base', 'run', 'leave', 'h;Q Cancel;got=Yes;ran err=;P=;Init;in=0 G=1033 F=1,234.5 VL=-1;END=done;stayed=0;G=1033 F=1,234.5;');
    end;
}
