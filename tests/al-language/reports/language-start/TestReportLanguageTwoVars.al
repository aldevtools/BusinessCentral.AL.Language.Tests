// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: local log codeunit 53820, reports 53822 to 53825, table 53826 (SaveAs target)
// local object: the reports and their log belong to this topic only.
// Facts, session language 1033, two report variables or one:
//   Two variables initialized before either runs: each runs OnInitReport once, at its first use. With Language := 1031 on
//   the variable, OnPreReport and later use 1031; without it, each report keeps what its own OnInitReport set.
//   After every step the caller has its own language again.
//   Rpt.Language and Rpt.FormatRegion before and after Run, Execute, RunModal, Print and SaveAs: see the tests.
//   A second Run starts the report again. A second Execute, RunModal, Print or SaveAs raises an error.
// Log entries: "@E" = " g=1033 March 5, 2024 1,234.5", "@D" = " g=1033 März 5, 2024 1,234.5",
// "@F" = " g=1033 mars 5, 2024 1,234.5" (GlobalLanguage, long date, decimal), "@RAN" = the second start error text.
// Not measured: other session languages; a second start of Execute, RunModal, Print after a region was set in a
// trigger (Execute after OnInitReport and OnPreReport region is measured, RunModal and Print are not); the content of
// the output; RunRequestPage.

codeunit 53820 "LT RTV Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        InitA: Integer;
        InitB: Integer;
        Pre: Integer;
        InitRegion: Text;
        PreRegion: Text;

    procedure Reset()
    begin
        Entries := '';
        InitA := 0;
        InitB := 0;
        Pre := 0;
        InitRegion := '';
        PreRegion := '';
    end;

    procedure SetInitA(NewLanguage: Integer)
    begin
        InitA := NewLanguage;
    end;

    procedure SetInitB(NewLanguage: Integer)
    begin
        InitB := NewLanguage;
    end;

    procedure SetPre(NewLanguage: Integer)
    begin
        Pre := NewLanguage;
    end;

    procedure SetRegions(NewInitRegion: Text; NewPreRegion: Text)
    begin
        InitRegion := NewInitRegion;
        PreRegion := NewPreRegion;
    end;

    procedure GetInitA(): Integer
    begin
        exit(InitA);
    end;

    procedure GetInitB(): Integer
    begin
        exit(InitB);
    end;

    procedure GetPre(): Integer
    begin
        exit(Pre);
    end;

    procedure GetInitRegion(): Text
    begin
        exit(InitRegion);
    end;

    procedure GetPreRegion(): Text
    begin
        exit(PreRegion);
    end;

    procedure Add(Part: Text)
    begin
        Entries += Part + '|';
    end;

    procedure State(Tag: Text)
    begin
        Add(Tag + ' g=' + Format(GlobalLanguage()) + ' ' + Format(DMY2Date(5, 3, 2024), 0, 4) + ' ' + Format(1234.5));
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

table 53826 "LT RTV Store"
{
    fields
    {
        field(1; K; Integer)
        {
            DataClassification = SystemMetadata;
        }
        field(2; Data; Blob)
        {
            DataClassification = SystemMetadata;
        }
    }
}

report 53822 "LT RTV Proc A"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.State('Aget L=' + Format(CurrReport.Language));
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitA() <> 0 then
            CurrReport.Language := Log.GetInitA();
        if Log.GetInitRegion() <> '' then
            CurrReport.FormatRegion := Log.GetInitRegion();
        Log.State('Ainit L=' + Format(CurrReport.Language));
    end;

    trigger OnPreReport()
    begin
        if Log.GetPre() <> 0 then
            CurrReport.Language := Log.GetPre();
        if Log.GetPreRegion() <> '' then
            CurrReport.FormatRegion := Log.GetPreRegion();
        Log.State('Apre L=' + Format(CurrReport.Language) + ' R=' + CurrReport.FormatRegion);
    end;

    var
        Log: Codeunit "LT RTV Log";

    procedure Touch()
    begin
    end;
}

report 53823 "LT RTV Proc B"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitB() <> 0 then
            CurrReport.Language := Log.GetInitB();
        Log.State('Binit L=' + Format(CurrReport.Language));
    end;

    trigger OnPreReport()
    begin
        Log.State('Bpre L=' + Format(CurrReport.Language));
    end;

    var
        Log: Codeunit "LT RTV Log";
}

report 53824 "LT RTV Xml"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitA() <> 0 then
            CurrReport.Language := Log.GetInitA();
        if Log.GetInitRegion() <> '' then
            CurrReport.FormatRegion := Log.GetInitRegion();
        Log.State('Xinit L=' + Format(CurrReport.Language));
    end;

    trigger OnPreReport()
    begin
        if Log.GetPre() <> 0 then
            CurrReport.Language := Log.GetPre();
        if Log.GetPreRegion() <> '' then
            CurrReport.FormatRegion := Log.GetPreRegion();
        Log.State('Xpre L=' + Format(CurrReport.Language) + ' R=' + CurrReport.FormatRegion);
    end;

    var
        Log: Codeunit "LT RTV Log";
}

report 53825 "LT RTV Outer"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
        }
    }

    trigger OnPreReport()
    var
        A1: Report "LT RTV Proc A";
    begin
        Log.State('Opre');
        A1.Language := 1031;
        Log.SetInitA(2057);
        A1.Touch();
        Log.State('Oused');
        A1.Run();
        Log.State('Oafter');
    end;

    var
        Log: Codeunit "LT RTV Log";
}

codeunit 53821 "Test Report Two Variables"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RTV Log";
        TempStore: Record "LT RTV Store" temporary;
        ReadText: Text;

    [Test]
    procedure A01_Two_1031_1031()
    begin
        Two(1031, 1031, false, true);
        AssertLog('start@E|Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    [Test]
    procedure A02_Two_2057_2057()
    begin
        Two(2057, 2057, false, true);
        AssertLog('start@E|Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    [Test]
    procedure A03_Two_1036_2057()
    begin
        Two(1036, 2057, false, true);
        AssertLog('start@E|Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    [Test]
    procedure A04_Two_1036_2057_RunReverse()
    begin
        Two(1036, 2057, true, true);
        AssertLog('start@E|Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|end@E|');
    end;

    [Test]
    procedure A05_Two_2057_1036()
    begin
        Two(2057, 1036, false, true);
        AssertLog('start@E|Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    [Test]
    procedure A06_Two_NoVarLanguage_1036_2057()
    begin
        Two(1036, 2057, false, false);
        AssertLog('start@E|Ainit L=1036@F|u1@E|Ainit L=2057@E|u2@E|Apre L=1036 R=@F|Aget L=1036@F|ran1@E|Apre L=2057 R=@E|Aget L=2057@E|ran2@E|end@E|');
    end;

    [Test]
    procedure A07_Two_NoVarLanguage_1036_2057_RunReverse()
    begin
        Two(1036, 2057, true, false);
        AssertLog('start@E|Ainit L=1036@F|u1@E|Ainit L=2057@E|u2@E|Apre L=2057 R=@E|Aget L=2057@E|ran2@E|Apre L=1036 R=@F|Aget L=1036@F|ran1@E|end@E|');
    end;

    [Test]
    procedure A08_DifferentReports()
    begin
        Different(false, true);
        AssertLog('Ainit L=2057@E|Binit L=1036@F|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ranA@E|Bpre L=1031@D|ranB@E|end@E|');
    end;

    [Test]
    procedure A09_DifferentReports_RunReverse()
    begin
        Different(true, true);
        AssertLog('Ainit L=2057@E|Binit L=1036@F|u1@E|u2@E|Bpre L=1031@D|ranB@E|Apre L=1031 R=@D|Aget L=1031@D|ranA@E|end@E|');
    end;

    [Test]
    procedure A10_DifferentReports_NoVarLanguage()
    begin
        Different(false, false);
        AssertLog('Ainit L=2057@E|u1@E|Binit L=1036@F|u2@E|Apre L=2057 R=@E|Aget L=2057@E|ranA@E|Bpre L=1036@F|ranB@E|end@E|');
    end;

    [Test]
    procedure A11_InitializedNeverRun()
    var
        A1: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(2057);
        A1.Language := 1031;
        A1.Touch();
        Log.State('end');
        AssertLog('Ainit L=2057@E|end@E|');
    end;

    [Test]
    procedure A12_FirstNeverRun_SecondRun()
    var
        A1: Report "LT RTV Proc A";
        A2: Report "LT RTV Proc A";
    begin
        Log.Reset();
        A1.Language := 1031;
        A2.Language := 1031;
        Log.SetInitA(2057);
        A1.Touch();
        Log.State('u1');
        Log.SetInitA(1036);
        A2.Touch();
        Log.State('u2');
        A2.Run();
        Log.State('ran2');
        Log.State('end');
        AssertLog('Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    [Test]
    procedure A13_ClearedBeforeRun()
    var
        A1: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(2057);
        A1.Language := 1031;
        A1.Touch();
        Log.State('u1');
        Clear(A1);
        Log.State('cleared');
        Log.SetInitA(0);
        A1.Run();
        Log.State('ran1');
        Log.State('end');
        AssertLog('Ainit L=2057@E|u1@E|cleared@E|Ainit L=1033@E|Apre L=1033 R=@E|Aget L=1033@E|ran1@E|end@E|');
    end;

    [Test]
    procedure A14_ThenStaticRun()
    var
        A1: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(2057);
        Log.SetInitB(1036);
        A1.Language := 1031;
        A1.Touch();
        Log.State('u1');
        Report.Run(Report::"LT RTV Proc B");
        Log.State('ranB');
        A1.Run();
        Log.State('ran1');
        Log.State('end');
        AssertLog('Ainit L=2057@E|u1@E|Binit L=1036@F|Bpre L=1036@F|ranB@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|end@E|');
    end;

    [Test]
    procedure A15_ThenStaticSaveAs()
    var
        A1: Report "LT RTV Proc A";
        Out: OutStream;
    begin
        Log.Reset();
        Log.SetInitA(2057);
        A1.Language := 1031;
        A1.Touch();
        Log.State('u1');
        Log.SetInitA(1036);
        NewTarget(Out);
        Report.SaveAs(Report::"LT RTV Xml", '', ReportFormat::Xml, Out);
        Log.State('savedX');
        A1.Run();
        Log.State('ran1');
        Log.State('end');
        AssertLog('Ainit L=2057@E|u1@E|Xinit L=1036@F|Xpre L=1036 R=@F|savedX@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|end@E|');
    end;

    [Test]
    procedure A16_VarUsedInsideRunningReport()
    begin
        Log.Reset();
        Report.Run(Report::"LT RTV Outer");
        Log.State('end');
        AssertLog('Opre@E|Ainit L=1033@E|Oused@E|Apre L=1031 R=@D|Aget L=1031@D|Oafter@E|end@E|');
    end;

    [Test]
    procedure A17_Two_SaveAs()
    var
        X1: Report "LT RTV Xml";
        X2: Report "LT RTV Xml";
        Out: OutStream;
    begin
        Log.Reset();
        X1.Language := 1031;
        X2.Language := 1031;
        Log.SetInitA(2057);
        X1.UseRequestPage(false);
        Log.State('u1');
        Log.SetInitA(1036);
        X2.UseRequestPage(false);
        Log.State('u2');
        NewTarget(Out);
        X1.SaveAs('', ReportFormat::Xml, Out);
        Log.State('saved1');
        X2.SaveAs('', ReportFormat::Xml, Out);
        Log.State('saved2');
        Log.State('end');
        AssertLog('Xinit L=1033@E|Xinit L=1033@E|u1@E|u2@E|Xpre L=1031 R=@D|saved1@E|Xpre L=1031 R=@D|saved2@E|end@E|');
    end;

    [Test]
    procedure A18_Two_Execute()
    var
        A1: Report "LT RTV Proc A";
        A2: Report "LT RTV Proc A";
    begin
        Log.Reset();
        A1.Language := 1031;
        A2.Language := 1031;
        Log.SetInitA(2057);
        A1.Touch();
        Log.State('u1');
        Log.SetInitA(1036);
        A2.Touch();
        Log.State('u2');
        A1.Execute('');
        Log.State('ran1');
        A2.Execute('');
        Log.State('ran2');
        Log.State('end');
        AssertLog('Ainit L=1033@E|Ainit L=1033@E|u1@E|u2@E|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|end@E|');
    end;

    // B: Run read before and after, then a second Run. Start: 1 Run, 2 Execute, 3 RunModal, 4 Print.
    [Test]
    procedure B101_Run_NothingSet()
    begin
        RunTwice(1, 0, 0, 0, '', '', '');
        AssertLog('Ainit L=1033@E|before L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B102_Run_CallerLanguage()
    begin
        RunTwice(1, 1031, 0, 0, '', '', '');
        AssertLog('Ainit L=1033@E|before L=1031 R=|again L=1031 R=|Apre L=1031 R=@D|Aget L=1031@D|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B103_Run_InitLanguage()
    begin
        RunTwice(1, 0, 2057, 0, '', '', '');
        AssertLog('Ainit L=2057@E|before L=2057 R=|again L=2057 R=|Apre L=2057 R=@E|Aget L=2057@E|ran@E|Ainit L=2057@E|after L=2057 R=|again L=2057 R=|Apre L=2057 R=@E|Aget L=2057@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B104_Run_PreLanguage()
    begin
        RunTwice(1, 0, 0, 1036, '', '', '');
        AssertLog('Ainit L=1033@E|before L=-1 R=|again L=-1 R=|Apre L=1036 R=@F|Aget L=1036@F|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B105_Run_CallerRegion()
    begin
        RunTwice(1, 0, 0, 0, 'de-DE', '', '');
        AssertLog('Ainit L=1033@E|before L=-1 R=de-DE|again L=-1 R=de-DE|Apre L=1033 R=de-DE g=1033 5. March 2024 1.234,5|Aget L=1033 g=1033 5. March 2024 1.234,5|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B106_Run_InitRegion()
    begin
        RunTwice(1, 0, 0, 0, '', 'en-GB', '');
        AssertLog('Ainit L=1033 g=1033 05 March 2024 1,234.5|before L=-1 R=en-GB|again L=-1 R=en-GB|Apre L=1033 R=en-GB g=1033 05 March 2024 1,234.5|Aget L=1033 g=1033 05 March 2024 1,234.5|ran@E|Ainit L=1033 g=1033 05 March 2024 1,234.5|after L=-1 R=en-GB|again L=-1 R=en-GB|Apre L=1033 R=en-GB g=1033 05 March 2024 1,234.5|Aget L=1033 g=1033 05 March 2024 1,234.5|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B107_Run_PreRegion()
    begin
        RunTwice(1, 0, 0, 0, '', '', 'fr-FR');
        AssertLog('Ainit L=1033@E|before L=-1 R=|again L=-1 R=|Apre L=1033 R=fr-FR g=1033 5 March 2024 1@N234,5|Aget L=1033 g=1033 5 March 2024 1@N234,5|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B108_Run_CallerAndInitLanguage()
    begin
        RunTwice(1, 1031, 2057, 0, '', '', '');
        AssertLog('Ainit L=2057@E|before L=1031 R=|again L=1031 R=|Apre L=1031 R=@D|Aget L=1031@D|ran@E|Ainit L=2057@E|after L=2057 R=|again L=2057 R=|Apre L=2057 R=@E|Aget L=2057@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B109_Run_CallerAndPreLanguage()
    begin
        RunTwice(1, 1031, 0, 1036, '', '', '');
        AssertLog('Ainit L=1033@E|before L=1031 R=|again L=1031 R=|Apre L=1031 R=@D|Aget L=1031@D|ran@E|Ainit L=1033@E|after L=-1 R=|again L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|after2 L=-1 R=|');
    end;

    [Test]
    procedure B206_Execute_InitRegion_SecondStartFails()
    begin
        asserterror RunTwice(2, 0, 0, 0, '', 'en-GB', '');
        Assert.ExpectedError(Expand('@RAN'));
    end;

    [Test]
    procedure B207_Execute_PreRegion_SecondStartFails()
    begin
        asserterror RunTwice(2, 0, 0, 0, '', '', 'fr-FR');
        Assert.ExpectedError(Expand('@RAN'));
    end;

    [Test]
    procedure B506_SaveAs_InitRegion_SecondStartFails()
    begin
        asserterror SaveTwice('en-GB', '');
        Assert.ExpectedError(Expand('@RAN'));
    end;

    [Test]
    procedure B507_SaveAs_PreRegion_SecondStartFails()
    begin
        asserterror SaveTwice('', 'fr-FR');
        Assert.ExpectedError(Expand('@RAN'));
    end;

    // C: read after the start, a second start inside a TryFunction, then Clear and read again.
    [Test]
    procedure C101_Run_ReadAfter_NothingSet()
    begin
        ReadAfter(1, 0, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1033 R=@E|Aget L=1033@E|ran@E|Ainit L=1033@E|after L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C102_Run_ReadAfter_CallerLanguage()
    begin
        ReadAfter(1, 1031, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|Ainit L=1033@E|after L=-1 R=|Apre L=1033 R=@E|Aget L=1033@E|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C201_Execute_NothingSet()
    begin
        ReadAfter(2, 0, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1033 R=@E|Aget L=1033@E|ran@E|after L=-1 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C202_Execute_CallerLanguage()
    begin
        ReadAfter(2, 1031, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|after L=1031 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C203_Execute_InitLanguage()
    begin
        ReadAfter(2, 0, 2057, 0, '');
        AssertLog('Ainit L=2057@E|Apre L=2057 R=@E|Aget L=2057@E|ran@E|after L=2057 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C204_Execute_PreLanguage()
    begin
        ReadAfter(2, 0, 0, 1036, '');
        AssertLog('Ainit L=1033@E|Apre L=1036 R=@F|Aget L=1036@F|ran@E|after L=1036 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C205_Execute_CallerRegion()
    begin
        ReadAfter(2, 0, 0, 0, 'de-DE');
        AssertLog('Ainit L=1033@E|Apre L=1033 R=de-DE g=1033 5. March 2024 1.234,5|Aget L=1033 g=1033 5. March 2024 1.234,5|ran@E|after L=-1 R=de-DE|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C208_Execute_CallerAndInitLanguage()
    begin
        ReadAfter(2, 1031, 2057, 0, '');
        AssertLog('Ainit L=2057@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|after L=1031 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C209_Execute_CallerAndPreLanguage()
    begin
        ReadAfter(2, 1031, 0, 1036, '');
        AssertLog('Ainit L=1033@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|after L=1036 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C301_RunModal_NothingSet()
    begin
        ReadAfter(3, 0, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1033 R=@E|Aget L=1033@E|ran@E|after L=-1 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C302_RunModal_CallerLanguage()
    begin
        ReadAfter(3, 1031, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|after L=1031 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C303_RunModal_InitLanguage()
    begin
        ReadAfter(3, 0, 2057, 0, '');
        AssertLog('Ainit L=2057@E|Apre L=2057 R=@E|Aget L=2057@E|ran@E|after L=2057 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C304_RunModal_PreLanguage()
    begin
        ReadAfter(3, 0, 0, 1036, '');
        AssertLog('Ainit L=1033@E|Apre L=1036 R=@F|Aget L=1036@F|ran@E|after L=1036 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C401_Print_NothingSet()
    begin
        ReadAfter(4, 0, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1033 R=@E|Aget L=1033@E|ran@E|after L=-1 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C402_Print_CallerLanguage()
    begin
        ReadAfter(4, 1031, 0, 0, '');
        AssertLog('Ainit L=1033@E|Apre L=1031 R=@D|Aget L=1031@D|ran@E|after L=1031 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C403_Print_InitLanguage()
    begin
        ReadAfter(4, 0, 2057, 0, '');
        AssertLog('Ainit L=2057@E|Apre L=2057 R=@E|Aget L=2057@E|ran@E|after L=2057 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C404_Print_PreLanguage()
    begin
        ReadAfter(4, 0, 0, 1036, '');
        AssertLog('Ainit L=1033@E|Apre L=1036 R=@F|Aget L=1036@F|ran@E|after L=1036 R=|2ND ERR @RAN|ran2nd@E|Ainit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C501_SaveAs_NothingSet()
    begin
        ReadAfterSaveAs(0, 0, 0, '');
        AssertLog('Xinit L=1033@E|Xpre L=1033 R=@E|ran@E|after L=-1 R=|2ND ERR @RAN|ran2nd@E|Xinit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C502_SaveAs_CallerLanguage()
    begin
        ReadAfterSaveAs(1031, 0, 0, '');
        AssertLog('Xinit L=1033@E|Xpre L=1031 R=@D|ran@E|after L=1031 R=|2ND ERR @RAN|ran2nd@E|Xinit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C503_SaveAs_InitLanguage()
    begin
        ReadAfterSaveAs(0, 2057, 0, '');
        AssertLog('Xinit L=2057@E|Xpre L=2057 R=@E|ran@E|after L=2057 R=|2ND ERR @RAN|ran2nd@E|Xinit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C504_SaveAs_PreLanguage()
    begin
        ReadAfterSaveAs(0, 0, 1036, '');
        AssertLog('Xinit L=1033@E|Xpre L=1036 R=@F|ran@E|after L=1036 R=|2ND ERR @RAN|ran2nd@E|Xinit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C505_SaveAs_CallerRegion()
    begin
        ReadAfterSaveAs(0, 0, 0, 'de-DE');
        AssertLog('Xinit L=1033@E|Xpre L=1033 R=de-DE g=1033 5. March 2024 1.234,5|ran@E|after L=-1 R=de-DE|2ND ERR @RAN|ran2nd@E|Xinit L=1033@E|cleared after L=-1 R=|');
    end;

    [Test]
    procedure C601_InitLanguageBeforeCallerAssign_Two()
    var
        A1: Report "LT RTV Proc A";
        A2: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(2057);
        A1.Language := 1031;
        Log.State('a1');
        Log.SetInitA(1036);
        A2.Language := 1031;
        Log.State('a2');
        Log.Add('L1=' + Format(A1.Language) + ' L2=' + Format(A2.Language));
        A1.Run();
        Log.State('ran1');
        A2.Run();
        Log.State('ran2');
        AssertLog('Ainit L=2057@E|a1@E|Ainit L=1036@F|a2@E|L1=1031 L2=1031|Apre L=1031 R=@D|Aget L=1031@D|ran1@E|Apre L=1031 R=@D|Aget L=1031@D|ran2@E|');
    end;

    local procedure Expand(Short: Text): Text
    var
        NarrowSpace: Text[1];
    begin
        // fr-FR groups digits with a narrow no-break space (U+202F).
        NarrowSpace := ' ';
        NarrowSpace[1] := 8239;
        Short := Short.Replace('@N', NarrowSpace);
        Short := Short.Replace('@E', ' g=1033 March 5, 2024 1,234.5');
        Short := Short.Replace('@D', ' g=1033 März 5, 2024 1,234.5');
        Short := Short.Replace('@F', ' g=1033 mars 5, 2024 1,234.5');
        exit(Short.Replace('@RAN', 'The object has been run. Use the function CLEAR(Report).'));
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expand(Expected), Log.Get(), 'Log in step order');
    end;

    local procedure Two(Language1: Integer; Language2: Integer; Reverse: Boolean; SetVarLanguage: Boolean)
    var
        A1: Report "LT RTV Proc A";
        A2: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.State('start');
        if SetVarLanguage then begin
            A1.Language := 1031;
            A2.Language := 1031;
        end;
        Log.SetInitA(Language1);
        A1.Touch();
        Log.State('u1');
        Log.SetInitA(Language2);
        A2.Touch();
        Log.State('u2');
        if Reverse then begin
            A2.Run();
            Log.State('ran2');
            A1.Run();
            Log.State('ran1');
        end else begin
            A1.Run();
            Log.State('ran1');
            A2.Run();
            Log.State('ran2');
        end;
        Log.State('end');
    end;

    local procedure Different(Reverse: Boolean; SetVarLanguage: Boolean)
    var
        A1: Report "LT RTV Proc A";
        B1: Report "LT RTV Proc B";
    begin
        Log.Reset();
        Log.SetInitA(2057);
        Log.SetInitB(1036);
        if SetVarLanguage then begin
            A1.Language := 1031;
            B1.Language := 1031;
        end;
        A1.UseRequestPage(false);
        Log.State('u1');
        B1.UseRequestPage(false);
        Log.State('u2');
        if Reverse then begin
            B1.Run();
            Log.State('ranB');
            A1.Run();
            Log.State('ranA');
        end else begin
            A1.Run();
            Log.State('ranA');
            B1.Run();
            Log.State('ranB');
        end;
        Log.State('end');
    end;

    local procedure RunTwice(Start: Integer; Caller: Integer; Init: Integer; Pre: Integer; CallerRegion: Text; InitRegion: Text; PreRegion: Text)
    var
        R: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(Init);
        Log.SetPre(Pre);
        Log.SetRegions(InitRegion, PreRegion);
        if Caller <> 0 then
            R.Language := Caller;
        if CallerRegion <> '' then
            R.FormatRegion := CallerRegion;
        Log.Add('before L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.Add('again L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        StartReport(Start, R);
        Log.State('ran');
        Log.Add('after L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.Add('again L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.SetInitA(0);
        Log.SetPre(0);
        Log.SetRegions('', '');
        StartReport(Start, R);
        Log.State('ran2nd');
        Log.Add('after2 L=' + Format(R.Language) + ' R=' + R.FormatRegion);
    end;

    local procedure StartReport(Start: Integer; var R: Report "LT RTV Proc A")
    begin
        case Start of
            1:
                R.Run();
            2:
                R.Execute('');
            3:
                R.RunModal();
            4:
                R.Print('');
        end;
    end;

    local procedure SaveTwice(InitRegion: Text; PreRegion: Text)
    var
        R: Report "LT RTV Xml";
        Out: OutStream;
    begin
        Log.Reset();
        Log.SetRegions(InitRegion, PreRegion);
        Log.Add('before L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.Add('again L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        NewTarget(Out);
        R.SaveAs('', ReportFormat::Xml, Out);
        Log.State('ran');
        Log.Add('after L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.Add('again L=' + Format(R.Language) + ' R=' + R.FormatRegion);
        Log.SetRegions('', '');
        NewTarget(Out);
        R.SaveAs('', ReportFormat::Xml, Out);
    end;

    local procedure ReadAfter(Start: Integer; Caller: Integer; Init: Integer; Pre: Integer; CallerRegion: Text)
    var
        R: Report "LT RTV Proc A";
    begin
        Log.Reset();
        Log.SetInitA(Init);
        Log.SetPre(Pre);
        if Caller <> 0 then
            R.Language := Caller;
        if CallerRegion <> '' then
            R.FormatRegion := CallerRegion;
        if not TryStart(Start, R) then
            Log.Add('START ERR ' + GetLastErrorText());
        Log.State('ran');
        Log.SetInitA(0);
        Log.SetPre(0);
        if TryRead(R) then
            Log.Add(ReadText)
        else
            Log.Add('READ ERR ' + GetLastErrorText());
        if not TryStart(Start, R) then
            Log.Add('2ND ERR ' + GetLastErrorText());
        Log.State('ran2nd');
        Clear(R);
        if TryRead(R) then
            Log.Add('cleared ' + ReadText);
    end;

    [TryFunction]
    local procedure TryRead(var R: Report "LT RTV Proc A")
    begin
        ReadText := 'after L=' + Format(R.Language) + ' R=' + R.FormatRegion;
    end;

    [TryFunction]
    local procedure TryStart(Start: Integer; var R: Report "LT RTV Proc A")
    begin
        StartReport(Start, R);
    end;

    local procedure ReadAfterSaveAs(Caller: Integer; Init: Integer; Pre: Integer; CallerRegion: Text)
    var
        R: Report "LT RTV Xml";
    begin
        Log.Reset();
        Log.SetInitA(Init);
        Log.SetPre(Pre);
        if Caller <> 0 then
            R.Language := Caller;
        if CallerRegion <> '' then
            R.FormatRegion := CallerRegion;
        if not TrySave(R) then
            Log.Add('START ERR ' + GetLastErrorText());
        Log.State('ran');
        Log.SetInitA(0);
        Log.SetPre(0);
        if TryReadXml(R) then
            Log.Add(ReadText)
        else
            Log.Add('READ ERR ' + GetLastErrorText());
        if not TrySave(R) then
            Log.Add('2ND ERR ' + GetLastErrorText());
        Log.State('ran2nd');
        Clear(R);
        if TryReadXml(R) then
            Log.Add('cleared ' + ReadText);
    end;

    [TryFunction]
    local procedure TryReadXml(var R: Report "LT RTV Xml")
    begin
        ReadText := 'after L=' + Format(R.Language) + ' R=' + R.FormatRegion;
    end;

    [TryFunction]
    local procedure TrySave(var R: Report "LT RTV Xml")
    var
        Out: OutStream;
    begin
        NewTarget(Out);
        R.SaveAs('', ReportFormat::Xml, Out);
    end;

    local procedure NewTarget(var Out: OutStream)
    begin
        Clear(TempStore);
        TempStore.Data.CreateOutStream(Out);
    end;
}
