// Report language over more shapes of a report start. Session language en-US in every test.
//
// What BC does: month names and Boolean texts follow the report language; date and number formats follow the FormatRegion
// in force (none, or en-US, gives the session's). A report variable with Language 1031 keeps 1031 from OnPreReport on,
// whatever OnInitReport, OnPreReport or OnAfterGetRecord assign. The caller has its own language again after the run.
//
// Not measured: BC 27.5 and 29.0 locally; a variable Language other than 1031 with a later assignment; a session language
// other than en-US; OnInitReport in a report with a FormatRegion property; report extension of a nested report.

codeunit 52960 "LT RPS Shape Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Where: Integer;
        Lang: Integer;
        Region: Text;
        InitLang: Integer;
        NestHow: Integer;

    procedure Reset(NewWhere: Integer; NewLang: Integer; NewRegion: Text; NewInit: Integer; NewNest: Integer)
    begin
        Entries := '';
        Where := NewWhere;
        Lang := NewLang;
        Region := NewRegion;
        InitLang := NewInit;
        NestHow := NewNest;
    end;

    procedure Nest(): Integer
    begin
        exit(NestHow);
    end;

    procedure LangAt(Here: Integer): Integer
    begin
        if (Here = 1) and (InitLang <> 0) then
            exit(InitLang);
        if Here = Where then
            exit(Lang);
        exit(0);
    end;

    procedure RegionAt(Here: Integer): Text
    begin
        if Here = Where then
            exit(Region);
        exit('');
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;

    procedure Add(Tag: Text)
    var
        D: Date;
        N: Decimal;
    begin
        D := DMY2Date(25, 3, 2026);
        N := 1234.5;
        Entries += Tag + '=' + Format(D) + ';' + Format(D, 0, 4) + ';' + Format(true) + ';' + Format(N) + '|';
    end;
}

report 52961 "LT RPS Shape Data"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; Col()) { }
            trigger OnAfterGetRecord()
            begin
                At(3, 'get');
            end;
        }
    }
    rendering
    {
        layout(L) { Type = RDLC; LayoutFile = './reports/language-start/LtRpsShapeData.rdlc'; }
    }

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnInitReport()
    begin
        At(1, 'init');
    end;

    trigger OnPreReport()
    begin
        At(2, 'pre');
    end;

    local procedure Col(): Text
    begin
        Log.Add('col');
        exit('x');
    end;

    local procedure At(Here: Integer; Tag: Text)
    begin
        if Log.LangAt(Here) <> 0 then
            CurrReport.Language := Log.LangAt(Here);
        if Log.RegionAt(Here) <> '' then
            CurrReport.FormatRegion := Log.RegionAt(Here);
        Log.Add(Tag);
    end;
}

report 52962 "LT RPS Shape Base"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'x') { }
        }
    }
    rendering
    {
        layout(L) { Type = RDLC; LayoutFile = './reports/language-start/LtRpsShapeBase.rdlc'; }
    }
}

reportextension 52962 "LT RPS Shape Base Ext" extends "LT RPS Shape Base"
{
    dataset
    {
        add(Row)
        {
            column(ExtC; ExtCol()) { }
        }
        modify(Row)
        {
            trigger OnAfterAfterGetRecord()
            begin
                Log.Add('extget');
            end;
        }
    }

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        Log.Add('extpre');
    end;

    local procedure ExtCol(): Text
    begin
        Log.Add('extcol');
        exit('y');
    end;
}

report 52963 "LT RPS Shape Proc"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        if Log.LangAt(2) <> 0 then
            CurrReport.Language := Log.LangAt(2);
        Log.Add('pre');
    end;
}

report 52964 "LT RPS Shape Proc Prop"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;
    FormatRegion = 'de-DE';

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        if Log.LangAt(2) <> 0 then
            CurrReport.Language := Log.LangAt(2);
        Log.Add('pre');
    end;
}

report 52965 "LT RPS Shape Rdlc Prop"
{
    UsageCategory = None;
    UseRequestPage = false;
    FormatRegion = 'de-DE';
    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'x') { }
        }
    }
    rendering
    {
        layout(L) { Type = RDLC; LayoutFile = './reports/language-start/LtRpsShapeRdlcProp.rdlc'; }
    }

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        if Log.LangAt(2) <> 0 then
            CurrReport.Language := Log.LangAt(2);
        Log.Add('pre');
    end;
}

report 52975 "LT RPS Shape Req"
{
    UsageCategory = None;
    ProcessingOnly = true;

    requestpage
    {
    }

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        if Log.LangAt(2) <> 0 then
            CurrReport.Language := Log.LangAt(2);
        Log.Add('pre');
    end;
}

report 52967 "LT RPS Shape Outer"
{
    UsageCategory = None;
    UseRequestPage = false;
    ProcessingOnly = true;

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    var
        Start: Codeunit "LT RPS Shape Start";
    begin
        if Log.Nest() > 100 then
            Start.Call(1, Log.Nest() - 100, 1031, '')
        else
            Start.Call(1, Log.Nest(), 0, '');
        Log.Add('outerafter');
    end;
}

report 52970 "LT RPS Shape Labels"
{
    UsageCategory = None;
    UseRequestPage = false;
    DefaultRenderingLayout = L;
    dataset
    {
        dataitem(Row; Integer)
        {
            DataItemTableView = sorting(Number) where(Number = const(1));
            column(TextC; 'x') { }
        }
    }
    rendering
    {
        layout(L) { Type = RDLC; LayoutFile = './reports/language-start/LtRpsShapeLabels.rdlc'; }
    }
    labels
    {
        Lbl = 'Hello';
    }

    var
        Log: Codeunit "LT RPS Shape Log";

    trigger OnPreReport()
    begin
        Log.Add('pre');
    end;
}

codeunit 52968 "LT RPS Shape Start"
{
    // How: 1 SaveAs Xml, 2 Run, 3 Execute, 4 Print
    procedure Call(Rep: Integer; How: Integer; VarLang: Integer; VarRegion: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Data: Report "LT RPS Shape Data";
        Base: Report "LT RPS Shape Base";
        Proc: Report "LT RPS Shape Proc";
        Prop: Report "LT RPS Shape Rdlc Prop";
        Labels: Report "LT RPS Shape Labels";
        Req: Report "LT RPS Shape Req";
        OutStr: OutStream;
        Id: Integer;
        Ok: Boolean;
    begin
        TempBlob.CreateOutStream(OutStr);
        Ok := true;
        if (VarLang = 0) and (VarRegion = '') then begin
            case Rep of
                1:
                    Id := Report::"LT RPS Shape Data";
                3:
                    Id := Report::"LT RPS Shape Proc";
                4:
                    Id := Report::"LT RPS Shape Proc Prop";
                5:
                    Id := Report::"LT RPS Shape Rdlc Prop";
                6:
                    Id := Report::"LT RPS Shape Req";
            end;
            case How of
                1:
                    Ok := Report.SaveAs(Id, '', ReportFormat::Xml, OutStr);
                2:
                    Report.Run(Id, Rep = 6);
                3:
                    Report.Execute(Id, '');
                4:
                    Report.Print(Id, '');
            end;
        end else
            case Rep of
                1:
                    begin
                        if VarLang <> 0 then
                            Data.Language := VarLang;
                        if VarRegion <> '' then
                            Data.FormatRegion := VarRegion;
                        case How of
                            1:
                                Ok := Data.SaveAs('', ReportFormat::Xml, OutStr);
                            3:
                                Data.Execute('');
                        end;
                    end;
                2:
                    begin
                        Base.Language := VarLang;
                        Base.Execute('');
                    end;
                3:
                    begin
                        Proc.Language := VarLang;
                        Proc.Print('');
                    end;
                5:
                    begin
                        Prop.Language := VarLang;
                        Prop.Execute('');
                    end;
                6:
                    begin
                        Req.Language := VarLang;
                        Req.UseRequestPage(true);
                        Req.Run();
                    end;
                7:
                    begin
                        Labels.Language := VarLang;
                        Ok := Labels.SaveAs('', ReportFormat::Xml, OutStr);
                    end;
            end;
        if not Ok then
            Error(GetLastErrorText());
    end;
}

codeunit 52969 "Test Report Language Shapes"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RPS Shape Log";

    [Test]
    procedure ExecuteVariable1031_ColumnExpression()
    begin
        Go(1, 3, 1031, '', 0, 0, '', 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure ExecuteVariable1031_ReportExtension()
    begin
        Go(2, 3, 1031, '', 0, 0, '', 0);
        AssertLog(De('extpre') + De('extget') + De('extcol') + En('after'));
    end;

    [Test]
    procedure SaveAsVariableRegionDeDE_Pre1031()
    begin
        Go(1, 1, 0, 'de-DE', 2, 1031, '', 0);
        AssertLog(En('init') + DeDe('pre') + DeDe('get') + DeDe('col') + En('after'));
    end;

    [Test]
    procedure SaveAsVariableRegionDeDE_Pre2057()
    begin
        Go(1, 1, 0, 'de-DE', 2, 2057, '', 0);
        AssertLog(En('init') + EnDe('pre') + EnDe('get') + EnDe('col') + En('after'));
    end;

    [Test]
    procedure ExecuteRegionProperty_Pre3079()
    begin
        Go(4, 3, 0, '', 2, 3079, '', 0);
        AssertLog(DeDe('pre') + En('after'));
    end;

    [Test]
    procedure RunRegionProperty_Pre2057()
    begin
        Go(4, 2, 0, '', 2, 2057, '', 0);
        AssertLog(EnDe('pre') + En('after'));
    end;

    [Test]
    procedure SaveAsRegionProperty_Pre2057()
    begin
        Go(5, 1, 0, '', 2, 2057, '', 0);
        AssertLog(EnDe('pre') + En('after'));
    end;

    [Test]
    procedure ExecuteVariable1031_RegionProperty()
    begin
        Go(5, 3, 1031, '', 0, 0, '', 0);
        AssertLog(DeDe('pre') + En('after'));
    end;

    [Test]
    procedure SaveAsVariable1031_Labels()
    begin
        Go(7, 1, 1031, '', 0, 0, '', 0);
        AssertLog(De('pre') + En('after'));
    end;

    [Test]
    procedure SaveAs_Pre1031_ThenRegionEnUS()
    begin
        Go(1, 1, 0, '', 2, 1031, 'en-US', 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure Execute_Pre3079_ThenRegionEnUS()
    begin
        Go(1, 3, 0, '', 2, 3079, 'en-US', 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure Print_Pre1031()
    begin
        Go(3, 4, 0, '', 2, 1031, '', 0);
        AssertLog(De('pre') + En('after'));
    end;

    [Test]
    procedure PrintVariable1031()
    begin
        Go(3, 4, 1031, '', 0, 0, '', 0);
        AssertLog(De('pre') + En('after'));
    end;

    [Test]
    [HandlerFunctions('RequestOk')]
    procedure RunRequestPage_Pre3079()
    begin
        Go(6, 2, 0, '', 2, 3079, '', 0);
        AssertLog(De('pre') + En('after'));
    end;

    [Test]
    [HandlerFunctions('RequestOk')]
    procedure RunVariable1031_RequestPage()
    begin
        Go(6, 2, 1031, '', 0, 0, '', 0);
        AssertLog(De('pre') + En('after'));
    end;

    [Test]
    procedure NestedExecute_Pre1031()
    begin
        Nested(3, 1031);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('outerafter') + En('after'));
    end;

    [Test]
    procedure NestedExecuteVariable1031()
    begin
        Nested(103, 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('outerafter') + En('after'));
    end;

    [Test]
    procedure ExecuteVariable1031_Init1036()
    begin
        Go(1, 3, 1031, '', 0, 0, '', 1036);
        AssertLog(Fr('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure SaveAsVariable1031_Init2067()
    begin
        Go(1, 1, 1031, '', 0, 0, '', 2067);
        AssertLog(Nl('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure Execute_Init1036()
    begin
        Go(1, 3, 0, '', 0, 0, '', 1036);
        AssertLog(Fr('init') + Fr('pre') + Fr('get') + Fr('col') + En('after'));
    end;

    [Test]
    procedure SaveAsVariable1031_PreAssigns2057()
    begin
        Go(1, 1, 1031, '', 2, 2057, '', 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure ExecuteVariable1031_GetAssigns1036()
    begin
        Go(1, 3, 1031, '', 3, 1036, '', 0);
        AssertLog(En('init') + De('pre') + De('get') + De('col') + En('after'));
    end;

    [Test]
    procedure SaveAsVariable1031_PreAssignsRegionDeDE()
    begin
        Go(1, 1, 1031, '', 2, 0, 'de-DE', 0);
        AssertLog(En('init') + DeDe('pre') + DeDe('get') + DeDe('col') + En('after'));
    end;

    [RequestPageHandler]
    procedure RequestOk(var RequestPage: TestRequestPage "LT RPS Shape Req")
    begin
        RequestPage.OK().Invoke();
    end;

    local procedure Go(Rep: Integer; How: Integer; VarLang: Integer; VarRegion: Text; Where: Integer; Lang: Integer; Region: Text; InitLang: Integer)
    var
        Start: Codeunit "LT RPS Shape Start";
        Previous: Integer;
    begin
        Previous := GlobalLanguage();
        GlobalLanguage(1033);
        Log.Reset(Where, Lang, Region, InitLang, 0);
        Start.Call(Rep, How, VarLang, VarRegion);
        Log.Add('after');
        GlobalLanguage(Previous);
    end;

    local procedure Nested(How: Integer; Lang: Integer)
    var
        Previous: Integer;
    begin
        Previous := GlobalLanguage();
        GlobalLanguage(1033);
        Log.Reset(2, Lang, '', 0, How);
        Report.Execute(Report::"LT RPS Shape Outer", '');
        Log.Add('after');
        GlobalLanguage(Previous);
    end;

    local procedure En(Tag: Text): Text
    begin
        exit(Tag + '=03/25/26;March 25, 2026;Yes;1,234.5|');
    end;

    local procedure De(Tag: Text): Text
    begin
        exit(Tag + '=03/25/26;März 25, 2026;Ja;1,234.5|');
    end;

    local procedure DeDe(Tag: Text): Text
    begin
        exit(Tag + '=25.03.26;25. März 2026;Ja;1.234,5|');
    end;

    local procedure EnDe(Tag: Text): Text
    begin
        exit(Tag + '=25.03.26;25. March 2026;Yes;1.234,5|');
    end;

    local procedure Fr(Tag: Text): Text
    begin
        exit(Tag + '=03/25/26;mars 25, 2026;Oui;1,234.5|');
    end;

    local procedure Nl(Tag: Text): Text
    begin
        exit(Tag + '=03/25/26;maart 25, 2026;Ja;1,234.5|');
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'Format results in trigger order');
    end;
}
