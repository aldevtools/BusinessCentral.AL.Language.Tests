// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope
// Fixtures used: Assert; objects of PageVarClearedPages.al
// Probe: written against al-runner issue 6924. What a Page variable holds after its RunModal ends in an error: page
// global, page extension global, LookupMode, Editable, Caption, GetRecord, OnInit. One fact per test.
// Test name: <page type>_<where the error came from>_<what is read afterwards>. NoError and RunThenHandler are controls.

codeunit 84962 "LT PVC Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Cfg: Codeunit "LT PVC Cfg";
        Assert: Codeunit Assert;
        Draining: Boolean;
        Global: Page "LT PVC CA";
        Got: Text;
        Read: Text;
        Depth: Integer;
        Inner: Boolean;
        Ran: Integer;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_PageGlobal()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'SD_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'SD_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_LookupMode()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'SD_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_Editable()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'SD_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_Caption()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC SD]', Got, 'SD_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_GetRecord()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'SD_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'SD_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'SD_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HSD')]
    procedure SD_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC SD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'SD_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_PageGlobal()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'NP_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'NP_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_LookupMode()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'NP_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_Editable()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'NP_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_Caption()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC NP]', Got, 'NP_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_GetRecord()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'NP_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'NP_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'NP_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HNP')]
    procedure NP_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC NP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'NP_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_PageGlobal()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'CD_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'CD_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_LookupMode()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'CD_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_Editable()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'CD_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_Caption()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC CD]', Got, 'CD_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_GetRecord()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'CD_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'CD_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'CD_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCD')]
    procedure CD_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CD";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'CD_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'CA_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'CA_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'CA_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'CA_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC CA]', Got, 'CA_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'CA_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'CA_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'CA_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'CA_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_PageGlobal()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'LI_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'LI_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_LookupMode()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'LI_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_Editable()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'LI_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_Caption()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC LI]', Got, 'LI_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_GetRecord()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'LI_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'LI_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'LI_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HLI')]
    procedure LI_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC LI";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'LI_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_PageGlobal()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'LP_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'LP_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_LookupMode()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'LP_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_Editable()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'LP_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_Caption()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC LP]', Got, 'LP_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_GetRecord()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'LP_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'LP_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'LP_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HLP')]
    procedure LP_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC LP";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'LP_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_PageGlobal()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'DO_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'DO_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_LookupMode()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'DO_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_Editable()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'DO_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_Caption()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC DO]', Got, 'DO_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_GetRecord()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'DO_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'DO_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'DO_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HDO')]
    procedure DO_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC DO";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'DO_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_PageGlobal()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'WS_Handler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_ExtensionGlobal()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'WS_Handler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_LookupMode()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'WS_Handler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_Editable()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'WS_Handler_Editable');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_Caption()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC WS]', Got, 'WS_Handler_Caption');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_GetRecord()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'WS_Handler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_OnInitAtNextCall()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=1,2', Got, 'WS_Handler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=1,2', Got, 'WS_Handler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HWS')]
    procedure WS_Handler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC WS";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'WS_Handler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | G=0', Got, 'CA_Action_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | X=0', Got, 'CA_Action_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | LM=F', Got, 'CA_Action_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | ED=T', Got, 'CA_Action_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | CAP=[LT PVC CA]', Got, 'CA_Action_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | GR=0', Got, 'CA_Action_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | INITCALL=1,2', Got, 'CA_Action_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | INITRUN=1,2', Got, 'CA_Action_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_Action_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('ACT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=TestWrapped:Dialog:ERR_ACT | AFTER=1', Got, 'CA_Action_GetRecordAfterSecondRun');
    end;

    [Test]
    procedure CA_NoHandler_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | G=0', Got, 'CA_NoHandler_PageGlobal');
    end;

    [Test]
    procedure CA_NoHandler_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | X=0', Got, 'CA_NoHandler_ExtensionGlobal');
    end;

    [Test]
    procedure CA_NoHandler_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | LM=F', Got, 'CA_NoHandler_LookupMode');
    end;

    [Test]
    procedure CA_NoHandler_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | ED=T', Got, 'CA_NoHandler_Editable');
    end;

    [Test]
    procedure CA_NoHandler_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | CAP=[LT PVC CA]', Got, 'CA_NoHandler_Caption');
    end;

    [Test]
    procedure CA_NoHandler_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | GR=0', Got, 'CA_NoHandler_GetRecord');
    end;

    [Test]
    procedure CA_NoHandler_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: ModalPage 84973 | INITCALL=1,2', Got, 'CA_NoHandler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnInit_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        Commit();
        Cfg.SetSource('INIT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_INIT | INITCALL=1,2', Got, 'CA_OnInit_OnInitAtNextCall');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnInit_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        Commit();
        Cfg.SetSource('INIT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_INIT | INITRUN=1,2', Got, 'CA_OnInit_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnInit_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        Commit();
        Cfg.SetSource('INIT');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_INIT | AFTER=1', Got, 'CA_OnInit_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_OPEN | G=0', Got, 'CA_OnOpenPage_PageGlobal');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_OPEN | X=0', Got, 'CA_OnOpenPage_ExtensionGlobal');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_OPEN | LM=F', Got, 'CA_OnOpenPage_LookupMode');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_OPEN | ED=T', Got, 'CA_OnOpenPage_Editable');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_OPEN | CAP=[LT PVC CA]', Got, 'CA_OnOpenPage_Caption');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_OPEN | GR=0', Got, 'CA_OnOpenPage_GetRecord');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_OPEN | INITCALL=1,2', Got, 'CA_OnOpenPage_OnInitAtNextCall');
        Clear(P);
        Commit();
        P.RunModal();
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_OPEN | INITRUN=1,2', Got, 'CA_OnOpenPage_OnInitAtNextRunModal');
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnOpenPage_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('OPEN');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_OPEN | AFTER=1', Got, 'CA_OnOpenPage_GetRecordAfterSecondRun');
        TakeQueuedHandler();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | G=0', Got, 'CA_OnFindRecord_PageGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | X=0', Got, 'CA_OnFindRecord_ExtensionGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | LM=F', Got, 'CA_OnFindRecord_LookupMode');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | ED=T', Got, 'CA_OnFindRecord_Editable');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | CAP=[LT PVC CA]', Got, 'CA_OnFindRecord_Caption');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | GR=0', Got, 'CA_OnFindRecord_GetRecord');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | INITCALL=1,2', Got, 'CA_OnFindRecord_OnInitAtNextCall');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | INITRUN=1,2', Got, 'CA_OnFindRecord_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnFindRecord_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('FIND');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_FIND | AFTER=1', Got, 'CA_OnFindRecord_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | G=0', Got, 'CA_OnAfterGetRecord_PageGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | X=0', Got, 'CA_OnAfterGetRecord_ExtensionGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | LM=F', Got, 'CA_OnAfterGetRecord_LookupMode');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | ED=T', Got, 'CA_OnAfterGetRecord_Editable');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | CAP=[LT PVC CA]', Got, 'CA_OnAfterGetRecord_Caption');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | GR=0', Got, 'CA_OnAfterGetRecord_GetRecord');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | INITCALL=1,2', Got, 'CA_OnAfterGetRecord_OnInitAtNextCall');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | INITRUN=1,2', Got, 'CA_OnAfterGetRecord_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetRecord_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGR | AFTER=1', Got, 'CA_OnAfterGetRecord_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | G=0', Got, 'CA_OnAfterGetCurrRecord_PageGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | X=0', Got, 'CA_OnAfterGetCurrRecord_ExtensionGlobal');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | LM=F', Got, 'CA_OnAfterGetCurrRecord_LookupMode');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | ED=T', Got, 'CA_OnAfterGetCurrRecord_Editable');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | CAP=[LT PVC CA]', Got, 'CA_OnAfterGetCurrRecord_Caption');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | GR=0', Got, 'CA_OnAfterGetCurrRecord_GetRecord');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | INITCALL=1,2', Got, 'CA_OnAfterGetCurrRecord_OnInitAtNextCall');
        Clear(P);
        Commit();
        P.RunModal();
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | INITRUN=1,2', Got, 'CA_OnAfterGetCurrRecord_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnAfterGetCurrRecord_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('AGCR');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=ClientPageAbort:FormAbort:ERR_AGCR | AFTER=1', Got, 'CA_OnAfterGetCurrRecord_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | G=0', Got, 'CA_OnQueryClosePage_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | X=0', Got, 'CA_OnQueryClosePage_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | LM=F', Got, 'CA_OnQueryClosePage_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | ED=T', Got, 'CA_OnQueryClosePage_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | CAP=[LT PVC CA]', Got, 'CA_OnQueryClosePage_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | GR=0', Got, 'CA_OnQueryClosePage_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | INITCALL=1,2', Got, 'CA_OnQueryClosePage_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | INITRUN=1,2', Got, 'CA_OnQueryClosePage_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnQueryClosePage_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('QUERY');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=MissingUIHandler:Unhandled UI: Message ERR_QUERY | AFTER=1', Got, 'CA_OnQueryClosePage_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | G=0', Got, 'CA_OnClosePage_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | X=0', Got, 'CA_OnClosePage_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | LM=F', Got, 'CA_OnClosePage_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | ED=T', Got, 'CA_OnClosePage_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | CAP=[LT PVC CA]', Got, 'CA_OnClosePage_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | GR=0', Got, 'CA_OnClosePage_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | INITCALL=1,2', Got, 'CA_OnClosePage_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | INITRUN=1,2', Got, 'CA_OnClosePage_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_OnClosePage_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('CLOSE');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=TestWrapped:One or more errors occurred while closing the page.\\ERR_CLOSE | AFTER=1', Got, 'CA_OnClosePage_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E= | G=5', Got, 'CA_NoError_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E= | X=6', Got, 'CA_NoError_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E= | LM=T', Got, 'CA_NoError_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E= | ED=F', Got, 'CA_NoError_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E= | CAP=[LTCap]', Got, 'CA_NoError_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E= | GR=2', Got, 'CA_NoError_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E= | INITCALL=1,1', Got, 'CA_NoError_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E= | INITRUN=1,1', Got, 'CA_NoError_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA')]
    procedure CA_NoError_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        Cfg.SetSource('');
        P.RunModal();
        Got := 'E= | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E= | AFTER=2', Got, 'CA_NoError_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_PageGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'G=';
        Got := Got + Format(P.GetG());
        Assert.AreEqual('E=Dialog:ERR_H | G=0', Got, 'CA_RunThenHandler_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_ExtensionGlobal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'X=';
        Got := Got + Format(P.LTPvcGetX());
        Assert.AreEqual('E=Dialog:ERR_H | X=0', Got, 'CA_RunThenHandler_ExtensionGlobal');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_LookupMode()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'LM=';
        Got := Got + B(P.LookupMode());
        Assert.AreEqual('E=Dialog:ERR_H | LM=F', Got, 'CA_RunThenHandler_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_Editable()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'ED=';
        Got := Got + B(P.Editable());
        Assert.AreEqual('E=Dialog:ERR_H | ED=T', Got, 'CA_RunThenHandler_Editable');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_Caption()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'CAP=';
        Got := Got + '[' + P.Caption() + ']';
        Assert.AreEqual('E=Dialog:ERR_H | CAP=[LT PVC CA]', Got, 'CA_RunThenHandler_Caption');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_GetRecord()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'GR=';
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | GR=0', Got, 'CA_RunThenHandler_GetRecord');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_OnInitAtNextCall()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITCALL=';
        Got := Got + Format(Cfg.InitCount());
        P.GetG();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITCALL=2,3', Got, 'CA_RunThenHandler_OnInitAtNextCall');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_OnInitAtNextRunModal()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'INITRUN=';
        Got := Got + Format(Cfg.InitCount());
        Commit();
        P.RunModal();
        Got := Got + ',' + Format(Cfg.InitCount());
        Assert.AreEqual('E=Dialog:ERR_H | INITRUN=2,3', Got, 'CA_RunThenHandler_OnInitAtNextRunModal');
    end;

    [Test]
    [HandlerFunctions('HCA,RCA')]
    procedure CA_RunThenHandler_GetRecordAfterSecondRun()
    var
        P: Page "LT PVC CA";
        Row: Record "LT PVC Row";
    begin
        Seed();
        P.SetG(5);
        P.LTPvcSetX(6);
        P.LookupMode(true);
        P.Editable(false);
        P.Caption('LTCap');
        Row.Get(2);
        P.SetRecord(Row);
        Commit();
        P.Run();
        Commit();
        Cfg.SetSource('H');
        asserterror P.RunModal();
        Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        Cfg.SetSource('');
        Got := Got + 'AFTER=';
        Commit();
        P.RunModal();
        Clear(Row);
        P.GetRecord(Row);
        Got := Got + Format(Row.PK);
        Assert.AreEqual('E=Dialog:ERR_H | AFTER=1', Got, 'CA_RunThenHandler_GetRecordAfterSecondRun');
    end;

    [Test]
    [HandlerFunctions('HOpen')]
    procedure CA_OpenVariable_PageGlobal()
    begin
        Seed();
        Global.SetG(5);
        Global.LookupMode(true);
        Commit();
        Got := '';
        Read := 'G';
        Inner := true;
        Global.RunModal();
        Assert.AreEqual('E=InvalidFormHandle:A page with the identical handle has previously been registered. | G=0', Got, 'CA_OpenVariable_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HOpen')]
    procedure CA_OpenVariable_LookupMode()
    begin
        Seed();
        Global.SetG(5);
        Global.LookupMode(true);
        Commit();
        Got := '';
        Read := 'LM';
        Inner := true;
        Global.RunModal();
        Assert.AreEqual('E=InvalidFormHandle:A page with the identical handle has previously been registered. | LM=F', Got, 'CA_OpenVariable_LookupMode');
    end;

    [Test]
    [HandlerFunctions('HOpen')]
    procedure CA_OpenVariableNoInnerRun_PageGlobal()
    begin
        Seed();
        Global.SetG(5);
        Global.LookupMode(true);
        Commit();
        Got := '';
        Read := 'G';
        Inner := false;
        Global.RunModal();
        Assert.AreEqual('E= | G=5', Got, 'CA_OpenVariableNoInnerRun_PageGlobal');
    end;

    [Test]
    [HandlerFunctions('HOpen')]
    procedure CA_OpenVariableNoInnerRun_LookupMode()
    begin
        Seed();
        Global.SetG(5);
        Global.LookupMode(true);
        Commit();
        Got := '';
        Read := 'LM';
        Inner := false;
        Global.RunModal();
        Assert.AreEqual('E= | LM=T', Got, 'CA_OpenVariableNoInnerRun_LookupMode');
    end;

    [ModalPageHandler]
    procedure HOpen(var T: TestPage "LT PVC CA")
    begin
        Depth += 1;
        if Depth > 1 then
            Error('ERR_INNER');
        if Inner then begin
            asserterror Global.RunModal();
            Got := 'E=' + GetLastErrorCode() + ':' + GetLastErrorText() + ' | ';
        end else
            Got := 'E= | ';
        Got := Got + Read + '=';
        if Read = 'G' then
            Got := Got + Format(Global.GetG())
        else
            Got := Got + B(Global.LookupMode());
        Depth -= 1;
    end;

    [ModalPageHandler]
    procedure HSD(var T: TestPage "LT PVC SD")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HNP(var T: TestPage "LT PVC NP")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HCD(var T: TestPage "LT PVC CD")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HCA(var T: TestPage "LT PVC CA")
    begin
        if Draining then
            exit;
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HLI(var T: TestPage "LT PVC LI")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HLP(var T: TestPage "LT PVC LP")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HDO(var T: TestPage "LT PVC DO")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [ModalPageHandler]
    procedure HWS(var T: TestPage "LT PVC WS")
    begin
        Cfg.HandlerRan();
        if Cfg.Source() = 'H' then
            Error('ERR_H');
        if Cfg.Source() = 'ACT' then
            T.Boom.Invoke();
    end;

    [PageHandler]
    procedure RCA(var T: TestPage "LT PVC CA")
    begin
    end;

    local procedure B(V: Boolean): Text
    begin
        if V then
            exit('T');
        exit('F');
    end;

    local procedure Seed()
    var
        Row: Record "LT PVC Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 3 do begin
            Row.PK := I;
            Row.Insert();
        end;
        Cfg.Reset();
        Depth := 0;
    end;
    // An error in OnOpenPage leaves HCA queued, and the next modal page that an action opens takes it (bc-linux 162).
    // In a later codeunit that fails, so this codeunit takes it itself. Draining: that page is already gone.
    local procedure TakeQueuedHandler()
    var
        Host: TestPage "MX IN Host";
    begin
        Draining := true;
        Host.OpenView();
        Host.OpenDrain.Invoke();
        Draining := false;
    end;

}
