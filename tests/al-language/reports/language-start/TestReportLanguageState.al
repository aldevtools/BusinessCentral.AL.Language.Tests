// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-language-method
// Scope: in-scope
// Fixtures used: local log codeunit 53827, reports 53829 to 53832, table 53826 (SaveAs target)
// local object: the reports and their log belong to this topic only.
// State rule of a report instance, session language 1033. State: initialized, F (Integer, starts at -1), ran.
//   1. The first use (assign or read Rpt.Language, procedure call, start) runs OnInitReport once. CurrReport.Language
//      assigned there writes F.
//   2. Rpt.Language := n writes F, after OnInitReport, so it replaces the trigger's value. Rpt.Language reads F.
//   3. A run starts in F if F is not -1, else in the caller's language.
//   4. CurrReport.Language := n in OnPreReport writes F. It changes the running language only if F was -1 at the start
//      of the run.
//   5. A normal end, an error in OnPreReport or a data item, and a cancelled request page set ran (CurrReport.Quit
//      too, not asserted here). A start of an instance with ran raises an error. An error in OnInitReport does not
//      set ran.
//   6. Run: the variable holds a new instance after every end.
//   7. RunModal: a new instance only when RunModal raises an error. Else the instance is kept.
//   8. Execute and SaveAs: the instance is kept. Clear(Rpt) gives a new instance.
//   9. No start, procedure call, error or nesting changes the caller's language.
// Log entries: "I", "P", "D", "O" = OnInitReport, OnPreReport, OnAfterGetRecord, OnPostReport with CurrReport.Language;
// "oI" to "oD" = the same triggers of the outer report ("oP" before and "oQ" after the nested start); "b", "r1" to "r3"
// = Rpt.Language read by the caller; "c" = a step of the caller; "@E", "@D", "@F", "@N" = GlobalLanguage 1033 with the
// month text March, März, mars, maart of the code that logged; "@RAN" = the error text of the second start.
// Not measured: other session languages; FormatRegion; Print; a static start with an OnPreReport assignment; an
// assignment in OnAfterGetRecord; a request page closed with OK; a report extension; a report variable assigned to
// another; a nested inner report with no language of its own.

codeunit 53827 "LT RST Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        InitLanguage: Integer;
        PreLanguage: Integer;
        Ending: Integer;
        Nest: Boolean;

    procedure Reset()
    begin
        Entries := '';
        Nest := false;
        Setup(0, 0, 0);
    end;

    // NewEnding: 0 = normal end, 1 = error in OnPreReport, 2 = error in the data item, 6 = error in OnInitReport.
    procedure Setup(NewInitLanguage: Integer; NewPreLanguage: Integer; NewEnding: Integer)
    begin
        InitLanguage := NewInitLanguage;
        PreLanguage := NewPreLanguage;
        Ending := NewEnding;
    end;

    procedure SetNest(NewNest: Boolean)
    begin
        Nest := NewNest;
    end;

    procedure GetInitLanguage(): Integer
    begin
        exit(InitLanguage);
    end;

    procedure GetPreLanguage(): Integer
    begin
        exit(PreLanguage);
    end;

    procedure GetEnding(): Integer
    begin
        exit(Ending);
    end;

    procedure GetNest(): Boolean
    begin
        exit(Nest);
    end;

    procedure Add(Part: Text)
    begin
        Entries += Part + ';';
    end;

    local procedure Caller(): Text
    begin
        exit(Format(GlobalLanguage()) + '/' + Format(DMY2Date(5, 3, 2024), 0, '<Month Text>'));
    end;

    procedure T(Tag: Text; Lang: Integer)
    begin
        Add(Tag + Format(Lang) + ':' + Caller());
    end;

    procedure C(Tag: Text)
    begin
        Add(Tag + '=' + Caller());
    end;

    procedure Failed(Tag: Text)
    begin
        Add(Tag + '=' + GetLastErrorText());
    end;

    procedure Get(): Text
    begin
        exit(Entries
            .Replace(':1033/March', '@E').Replace('=1033/March', '@E')
            .Replace(':1033/März', '@D').Replace(':1033/mars', '@F').Replace(':1033/maart', '@N')
            .Replace('The object has been run. Use the function CLEAR(Report).', '@RAN'));
    end;
}

report 53829 "LT RST Report"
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
                Log.T('D', CurrReport.Language);
                if Log.GetEnding() = 2 then
                    Error('E2');
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.T('I', CurrReport.Language);
        if Log.GetEnding() = 6 then
            Error('E6');
    end;

    trigger OnPreReport()
    begin
        if Log.GetPreLanguage() <> 0 then
            CurrReport.Language := Log.GetPreLanguage();
        Log.T('P', CurrReport.Language);
        if Log.GetEnding() = 1 then
            Error('E1');
    end;

    trigger OnPostReport()
    begin
        Log.T('O', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RST Log";

    procedure Touch()
    begin
    end;
}

report 53830 "LT RST Request"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));

            trigger OnAfterGetRecord()
            begin
                Log.T('D', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.T('I', CurrReport.Language);
    end;

    trigger OnPreReport()
    begin
        Log.T('P', CurrReport.Language);
    end;

    trigger OnPostReport()
    begin
        Log.T('O', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RST Log";
}

report 53831 "LT RST Xml"
{
    UseRequestPage = false;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = const(1));
            column(Num; Number) { }

            trigger OnAfterGetRecord()
            begin
                Log.T('D', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.T('I', CurrReport.Language);
        if Log.GetEnding() = 6 then
            Error('E6');
    end;

    trigger OnPreReport()
    begin
        Log.T('P', CurrReport.Language);
    end;

    trigger OnPostReport()
    begin
        Log.T('O', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RST Log";
}

report 53832 "LT RST Outer"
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
                Log.T('oD', CurrReport.Language);
            end;
        }
    }

    trigger OnInitReport()
    begin
        if Log.GetInitLanguage() <> 0 then
            CurrReport.Language := Log.GetInitLanguage();
        Log.T('oI', CurrReport.Language);
    end;

    trigger OnPreReport()
    var
        OuterInit: Integer;
        OuterPre: Integer;
    begin
        Log.T('oP', CurrReport.Language);
        OuterInit := Log.GetInitLanguage();
        OuterPre := Log.GetPreLanguage();
        Log.Setup(1036, 0, 0);
        if Log.GetNest() then
            Report.Run(Report::"LT RST Report", false);
        Log.Setup(OuterInit, OuterPre, 0);
        Log.T('oQ', CurrReport.Language);
    end;

    var
        Log: Codeunit "LT RST Log";
}

codeunit 53828 "Test Report Language State"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RST Log";
        TempStore: Record "LT RTV Store" temporary;
        Seen: Integer;

    [Test]
    procedure S01_Execute_BothTriggersAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 1043, 0);
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1036@F;P1036@F;D1036@F;O1036@F;c1@E;r1=1043;E2=@RAN;c2@E;r2=1043;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S02_Execute_PreAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 0);
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1043@N;D1043@N;O1043@N;c1@E;r1=1043;E2=@RAN;c2@E;r2=1043;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S03_Execute_PreAssign_ErrorInOnPreReport()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 1);
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1043@N;E1=E1;c1@E;r1=1043;E2=@RAN;c2@E;r2=1043;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S04_Execute_NothingAssigned()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 0, 0);
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1033@E;D1033@E;O1033@E;c1@E;r1=-1;E2=@RAN;c2@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S05_RunModal_PreAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 0);
        Log.C('c0');
        if not Start(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1043@N;D1043@N;O1043@N;c1@E;r1=1043;E2=@RAN;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S06_RunModal_PreAssign_ErrorInOnPreReport()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 1);
        Log.C('c0');
        if not Start(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1043@N;E1=E1;c1@E;I1033@E;r1=-1;P1033@E;D1033@E;O1033@E;c2@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    [HandlerFunctions('CancelRequestPage')]
    procedure S07_RunModal_InitAssign_RequestPageCancelled()
    var
        R: Report "LT RST Request";
    begin
        Init(1036, 0, 0);
        Log.C('c0');
        if not StartRequest(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadRequestLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not StartRequest(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadRequestLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadRequestLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1036@F;c1@E;r1=1036;E2=@RAN;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S08_Run_InitAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        Log.C('c0');
        if not Start(R, 'R') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'R') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1033@E;r1=-1;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S09_Run_PreAssign_ErrorInOnPreReport()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 1);
        Log.C('c0');
        if not Start(R, 'R') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'R') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('c0@E;I1033@E;P1043@N;E1=E1;c1@E;I1033@E;r1=-1;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S10_Execute_VarLanguage_InitAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        R.Language := 1031;
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1036@F;c0@E;P1031@D;D1031@D;O1031@D;c1@E;r1=1031;E2=@RAN;c2@E;r2=1031;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S11_Execute_VarLanguage_PreAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 0);
        R.Language := 1031;
        Log.C('c0');
        if not Start(R, 'E') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'E') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1033@E;c0@E;P1031@D;D1031@D;O1031@D;c1@E;r1=1043;E2=@RAN;c2@E;r2=1043;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S12_RunModal_VarLanguage_InitAssign_ErrorInOnPreReport()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 1);
        R.Language := 1031;
        Log.C('c0');
        if not Start(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1036@F;c0@E;P1031@D;E1=E1;c1@E;I1033@E;r1=-1;P1033@E;D1033@E;O1033@E;c2@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    [HandlerFunctions('CancelRequestPage')]
    procedure S13_Run_VarLanguage_InitAssign_RequestPageCancelled()
    var
        R: Report "LT RST Request";
    begin
        Init(1036, 0, 0);
        R.Language := 1031;
        Log.C('c0');
        if not StartRequest(R, 'R') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadRequestLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not StartRequest(R, 'R') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadRequestLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadRequestLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1036@F;c0@E;c1@E;I1033@E;r1=-1;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S14_RunModal_ReadBefore_PreAssign()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 1043, 0);
        Log.Add('b=' + Format(R.Language));
        Log.C('c0');
        if not Start(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1033@E;b=-1;c0@E;P1043@N;D1043@N;O1043@N;c1@E;r1=1043;E2=@RAN;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S15_RunModal_ReadBefore_NothingAssigned()
    var
        R: Report "LT RST Report";
    begin
        Init(0, 0, 0);
        Log.Add('b=' + Format(R.Language));
        Log.C('c0');
        if not Start(R, 'M') then
            Log.Failed('E1');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        if ReadLanguage(R) then
            Log.Add('r1=' + Format(Seen))
        else
            Log.Failed('r1ERR');
        if not Start(R, 'M') then
            Log.Failed('E2');
        Log.C('c2');
        if ReadLanguage(R) then
            Log.Add('r2=' + Format(Seen))
        else
            Log.Failed('r2ERR');
        Clear(R);
        if ReadLanguage(R) then
            Log.Add('r3=' + Format(Seen))
        else
            Log.Failed('r3ERR');
        Log.C('c3');
        AssertLog('I1033@E;b=-1;c0@E;P1033@E;D1033@E;O1033@E;c1@E;r1=-1;E2=@RAN;c2@E;I1033@E;r2=-1;I1033@E;r3=-1;c3@E;');
    end;

    [Test]
    procedure S16_StaticRun_ThenStaticRun()
    begin
        Init(1036, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;');
    end;

    [Test]
    procedure S17_StaticRun_ThenStaticRunWithInitAssign()
    begin
        Init(1036, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c1');
        Log.Setup(1043, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1043@N;P1043@N;D1043@N;O1043@N;c2@E;');
    end;

    [Test]
    procedure S18_Execute_ThenStaticRun()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        R.Execute('');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;');
    end;

    [Test]
    procedure S19_ProcedureCall_ThenRunOfAnotherVariable()
    var
        R1: Report "LT RST Report";
        R2: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        R1.Touch();
        Log.C('c1');
        Log.Setup(1043, 0, 0);
        R2.Run();
        Log.C('c2');
        AssertLog('I1036@F;c1@E;I1043@N;P1043@N;D1043@N;O1043@N;c2@E;');
    end;

    [Test]
    procedure S20_VarLanguageRun_ThenStaticRun()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        R.Language := 1031;
        R.Run();
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('I1036@F;P1031@D;D1031@D;O1031@D;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;');
    end;

    [Test]
    procedure S21_StaticSaveAs_ThenStaticSaveAsWithInitAssign()
    var
        Out: OutStream;
    begin
        Init(1036, 0, 0);
        NewTarget(Out);
        Report.SaveAs(Report::"LT RST Xml", '', ReportFormat::Xml, Out);
        Log.C('c1');
        Log.Setup(1043, 0, 0);
        NewTarget(Out);
        Report.SaveAs(Report::"LT RST Xml", '', ReportFormat::Xml, Out);
        Log.C('c2');
        AssertLog('I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1043@N;P1043@N;D1043@N;O1043@N;c2@E;');
    end;

    [Test]
    procedure S22_StaticRunFailsInOnPreReport_ThenLaterRuns()
    var
        R: Report "LT RST Report";
    begin
        Init(1036, 0, 1);
        asserterror begin
            Report.Run(Report::"LT RST Report", false);
            Error('NONE');
        end;
        Log.Failed('E');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        Log.Setup(0, 0, 0);
        R.Language := 1031;
        R.Run();
        Log.C('c3');
        AssertLog('I1036@F;P1036@F;E=E1;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;P1031@D;D1031@D;O1031@D;c3@E;');
    end;

    [Test]
    procedure S23_VarLanguageRunModalFailsInDataItem_ThenLaterRuns()
    var
        R1: Report "LT RST Report";
        R3: Report "LT RST Report";
    begin
        Init(1036, 0, 2);
        asserterror begin
            R1.Language := 1031;
            R1.RunModal();
            Error('NONE');
        end;
        Log.Failed('E');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        Log.Setup(0, 0, 0);
        R3.Language := 1031;
        R3.Run();
        Log.C('c3');
        AssertLog('I1036@F;P1031@D;D1031@D;E=E2;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;P1031@D;D1031@D;O1031@D;c3@E;');
    end;

    [Test]
    procedure S24_SaveAsFailsInOnInitReport_ThenLaterRuns()
    var
        R1: Report "LT RST Xml";
        R3: Report "LT RST Report";
        Out: OutStream;
    begin
        Init(1036, 0, 6);
        asserterror begin
            NewTarget(Out);
            R1.SaveAs('', ReportFormat::Xml, Out);
            Error('NONE');
        end;
        Log.Failed('E');
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        Log.Setup(0, 0, 0);
        R3.Language := 1031;
        R3.Run();
        Log.C('c3');
        AssertLog('I1036@F;E=E6;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;P1031@D;D1031@D;O1031@D;c3@E;');
    end;

    [Test]
    procedure S25_NestedRunFromOnPreReport_OuterStaticRun()
    begin
        Init(1053, 0, 0);
        Log.SetNest(true);
        Report.Run(Report::"LT RST Outer", false);
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Log.SetNest(false);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('oI1053@F;oP1053@F;I1036@F;P1036@F;D1036@F;O1036@F;oQ1053@F;oD1053@F;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;');
    end;

    [Test]
    procedure S26_NestedRunFromOnPreReport_OuterVarLanguage()
    var
        R: Report "LT RST Outer";
    begin
        Init(0, 0, 0);
        Log.SetNest(true);
        R.Language := 1031;
        R.Run();
        Log.C('c1');
        Log.Setup(0, 0, 0);
        Log.SetNest(false);
        Report.Run(Report::"LT RST Report", false);
        Log.C('c2');
        AssertLog('oI1033@E;oP1031@D;I1036@F;P1036@F;D1036@F;O1036@F;oQ1031@D;oD1031@D;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;');
    end;

    [Test]
    procedure S27_ThreeStarts_RunModalExecuteStaticRunModal()
    var
        R1: Report "LT RST Report";
        R2: Report "LT RST Report";
    begin
        Init(1036, 0, 0);
        R1.RunModal();
        Log.C('c1');
        Log.Setup(0, 0, 0);
        R2.Execute('');
        Log.C('c2');
        Log.Setup(0, 0, 0);
        Report.RunModal(Report::"LT RST Report", false);
        Log.C('c3');
        AssertLog('I1036@F;P1036@F;D1036@F;O1036@F;c1@E;I1033@E;P1033@E;D1033@E;O1033@E;c2@E;I1033@E;P1033@E;D1033@E;O1033@E;c3@E;');
    end;

    local procedure Init(InitLanguage: Integer; PreLanguage: Integer; Ending: Integer)
    begin
        GlobalLanguage(1033);
        Log.Reset();
        Log.Setup(InitLanguage, PreLanguage, Ending);
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'log of triggers and language reads');
    end;

    local procedure NewTarget(var Out: OutStream)
    begin
        Clear(TempStore);
        TempStore.Data.CreateOutStream(Out);
    end;

    [TryFunction]
    local procedure Start(var R: Report "LT RST Report"; How: Text)
    begin
        case How of
            'R':
                R.Run();
            'M':
                R.RunModal();
            'E':
                R.Execute('');
        end;
    end;

    [TryFunction]
    local procedure ReadLanguage(var R: Report "LT RST Report")
    begin
        Seen := R.Language;
    end;

    [TryFunction]
    local procedure StartRequest(var R: Report "LT RST Request"; How: Text)
    begin
        case How of
            'R':
                R.Run();
            'M':
                R.RunModal();
        end;
    end;

    [TryFunction]
    local procedure ReadRequestLanguage(var R: Report "LT RST Request")
    begin
        Seen := R.Language;
    end;

    [RequestPageHandler]
    procedure CancelRequestPage(var RequestPage: TestRequestPage "LT RST Request")
    begin
        RequestPage.Cancel().Invoke();
    end;
}
