// SaveValues = true on a report without an extension: which values the next run starts from, after a run that stored them and after the
// stored row of table Object Options was deleted (DeleteAll, or Delete row by row). The tests ending in _Rows count that row.
// Fixtures used: the objects of this file, Probe Observer (codeunit 69160).
report 87989 "RPT SVS Plain"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field("Some Filter"; SomeFilter) { ApplicationArea = All; } } }
    }
    var
        SomeFilter: Text;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', SomeFilter);
    end;
}

report 87990 "RPT SVS Extra Global"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field("Some Filter"; SomeFilter) { ApplicationArea = All; } } }
    }
    var
        SomeFilter: Text;
        Other: Integer;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', SomeFilter);
    end;
}

enum 87989 "RPT SVS Kind"
{
    value(0; Alpha) { }
    value(1; Beta) { }
}

report 87992 "RPT SVS T Int"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Integer;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87993 "RPT SVS T Dec"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Decimal;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87994 "RPT SVS T Dat"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Date;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87995 "RPT SVS T Dtm"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: DateTime;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87996 "RPT SVS T Tim"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Time;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87997 "RPT SVS T Gui"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Guid;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87998 "RPT SVS T Cod"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Code[20];

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87999 "RPT SVS T Opt"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Option First,Second,Third;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 88000 "RPT SVS T Enu"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Enum "RPT SVS Kind";

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 88001 "RPT SVS T Big"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: BigInteger;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 88002 "RPT SVS T Dur"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: Duration;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 88003 "RPT SVS T Dfm"
{
    ProcessingOnly = true;
    UsageCategory = None;
    requestpage
    {
        SaveValues = true;
        layout { area(content) { field(Val; Val) { ApplicationArea = All; } } }
    }
    var
        Val: DateFormula;

    trigger OnPreReport()
    var
        Log: Codeunit "RPT SVS Log";
    begin
        Log.Add('run sees', Format(Val, 0, 9));
    end;
}

report 87991 "RPT SVS Filter"
{
    ProcessingOnly = true;
    UsageCategory = None;
    dataset
    {
        dataitem(Num; Integer)
        {
            RequestFilterFields = Number;

            trigger OnPreDataItem()
            var
                Log: Codeunit "RPT SVS Log";
            begin
                Log.Add('filter', Num.GetFilter(Number));
                Log.Add('count', Format(Num.Count()));
                CurrReport.Break();
            end;
        }
    }
    requestpage { SaveValues = true; }
}

codeunit 87989 "RPT SVS Log"
{
    SingleInstance = true;
    var
        Names: List of [Text];
        Values: List of [Text];

    procedure Start()
    begin
        Clear(Names);
        Clear(Values);
    end;

    procedure Add(N: Text; V: Text)
    begin
        Names.Add(N);
        Values.Add(V);
    end;

    procedure Flush(var Observer: Codeunit "Probe Observer"; Prefix: Text)
    var
        i: Integer;
    begin
        Observer.Observe(Prefix + ' entries', Format(Names.Count()));
        for i := 1 to Names.Count() do
            Observer.Observe(Prefix + ' ' + Names.Get(i), Values.Get(i));
        Clear(Names);
        Clear(Values);
    end;
}

codeunit 87990 "RPT SVS Stored Tests"
{
    // local object: each test commits, and stores request page values of the reports of this file.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVS Log";
        SetMode: Boolean;
        SetTxt: Text;
        SeenTxt: Text;
    local procedure Clear7(Id: Integer)
    var
        ObjectOptions: Record "Object Options";
    begin
        // The _Rows tests do not read the log. Its SingleInstance codeunit keeps their entries when the next test runs in the same session.
        Log.Start();
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Id);
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure DeleteOneByOne(Id: Integer; RunTrigger: Boolean)
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Id);
        if ObjectOptions.FindSet() then
            repeat
                ObjectOptions.Delete(RunTrigger);
            until ObjectOptions.Next() = 0;
        Commit();
    end;

    local procedure Rows(Id: Integer): Text
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Id);
        exit(Format(ObjectOptions.Count()));
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure N01_IdTrue()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-N01_IdTrue';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", true);
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Plain");
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-N01_IdTrue');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure N01_IdTrue_Rows()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-N01_IdTrue';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", true);
        Observer.Observe('rows after save', Rows(Report::"RPT SVS Plain"));
        Clear7(Report::"RPT SVS Plain");
        Observer.Observe('rows after delete', Rows(Report::"RPT SVS Plain"));
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Expect('rows after save', '1');
        Observer.Expect('rows after delete', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure N02_IdTrueFalse()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-N02_IdTrueFalse';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", true, false);
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Plain");
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-N02_IdTrueFalse');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerE')]
    procedure N07_ExtraGlobal()
    var
        Rep: Report "RPT SVS Extra Global";
    begin
        Clear7(Report::"RPT SVS Extra Global");
        SetMode := true;
        SetTxt := 'OBO-N07_ExtraGlobal';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global");
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Extra Global");
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-N07_ExtraGlobal');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerE')]
    procedure N07_ExtraGlobal_Rows()
    var
        Rep: Report "RPT SVS Extra Global";
    begin
        Clear7(Report::"RPT SVS Extra Global");
        SetMode := true;
        SetTxt := 'OBO-N07_ExtraGlobal';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global");
        Observer.Observe('rows after save', Rows(Report::"RPT SVS Extra Global"));
        Clear7(Report::"RPT SVS Extra Global");
        Observer.Observe('rows after delete', Rows(Report::"RPT SVS Extra Global"));
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global");
        Observer.Expect('rows after save', '1');
        Observer.Expect('rows after delete', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure N01_IdTrue_NoPage()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-N01_IdTrue_NoPage';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", true);
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Plain");
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", false);
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-N01_IdTrue_NoPage');
        Observer.Expect('page shows', 'not read');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerE')]
    procedure N07_ExtraGlobal_NoPage()
    var
        Rep: Report "RPT SVS Extra Global";
    begin
        Clear7(Report::"RPT SVS Extra Global");
        SetMode := true;
        SetTxt := 'OBO-N07_ExtraGlobal_NoPage';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global");
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Extra Global");
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Extra Global", false);
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-N07_ExtraGlobal_NoPage');
        Observer.Expect('page shows', 'not read');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Static()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Static';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-One_Static');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Static_Rows()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Static';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('rows after save', Rows(Report::"RPT SVS Plain"));
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        Observer.Observe('rows after delete', Rows(Report::"RPT SVS Plain"));
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Expect('rows after save', '1');
        Observer.Expect('rows after delete', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_StaticTrigger()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_StaticTrigger';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Plain", true);
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-One_StaticTrigger');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Static_NoPage()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Static_NoPage';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", false);
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-One_Static_NoPage');
        Observer.Expect('page shows', 'not read');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Variable()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Variable';
        Commit();
        Rep.RunModal();
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-One_Variable');
        Observer.Expect('page shows', '');
        Observer.Expect('next entries', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Variable_Rows()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Variable';
        Commit();
        Rep.RunModal();
        Observer.Observe('rows after save', Rows(Report::"RPT SVS Plain"));
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        Observer.Observe('rows after delete', Rows(Report::"RPT SVS Plain"));
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain");
        Observer.Expect('rows after save', '1');
        Observer.Expect('rows after delete', '0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HandlerP')]
    procedure One_Variable_NoPage()
    var
        Rep: Report "RPT SVS Plain";
    begin
        Clear7(Report::"RPT SVS Plain");
        SetMode := true;
        SetTxt := 'OBO-One_Variable_NoPage';
        Commit();
        Rep.RunModal();
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Plain", false);
        SetMode := false;
        SeenTxt := 'not read';
        Commit();
        Report.RunModal(Report::"RPT SVS Plain", false);
        Observer.Observe('page shows', SeenTxt);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'OBO-One_Variable_NoPage');
        Observer.Expect('page shows', 'not read');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HandlerP(var RP: TestRequestPage "RPT SVS Plain")
    begin
        if SetMode then begin
            RP."Some Filter".SetValue(SetTxt);
            RP.OK().Invoke();
        end else begin
            SeenTxt := RP."Some Filter".Value();
            RP.Cancel().Invoke();
        end;
    end;

    [RequestPageHandler]
    procedure HandlerE(var RP: TestRequestPage "RPT SVS Extra Global")
    begin
        if SetMode then begin
            RP."Some Filter".SetValue(SetTxt);
            RP.OK().Invoke();
        end else begin
            SeenTxt := RP."Some Filter".Value();
            RP.Cancel().Invoke();
        end;
    end;

    [Test]
    [HandlerFunctions('HInt')]
    procedure TInt_Static()
    var
        Rep: Report "RPT SVS T Int";
    begin
        Clear7(Report::"RPT SVS T Int");
        Commit();
        Report.RunModal(Report::"RPT SVS T Int");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Int", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '42');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '42');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HInt')]
    procedure TInt_Static_Rows()
    var
        Rep: Report "RPT SVS T Int";
    begin
        Clear7(Report::"RPT SVS T Int");
        Commit();
        Report.RunModal(Report::"RPT SVS T Int");
        Observer.Observe('rows after save', Rows(Report::"RPT SVS T Int"));
        Commit();
        Report.RunModal(Report::"RPT SVS T Int", false);
        Observer.Expect('rows after save', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HInt')]
    procedure TInt_Variable()
    var
        Rep: Report "RPT SVS T Int";
    begin
        Clear7(Report::"RPT SVS T Int");
        Commit();
        Report.RunModal(Report::"RPT SVS T Int");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '42');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '42');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HInt')]
    procedure TInt_Variable_Rows()
    var
        Rep: Report "RPT SVS T Int";
    begin
        Clear7(Report::"RPT SVS T Int");
        Commit();
        Report.RunModal(Report::"RPT SVS T Int");
        Observer.Observe('rows after save', Rows(Report::"RPT SVS T Int"));
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Observer.Expect('rows after save', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HInt(var RP: TestRequestPage "RPT SVS T Int")
    var
        V: Integer;
    begin
        V := 42;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDec')]
    procedure TDec_Static()
    var
        Rep: Report "RPT SVS T Dec";
    begin
        Clear7(Report::"RPT SVS T Dec");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dec");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Dec", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '12.5');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '12.5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDec')]
    procedure TDec_Variable()
    var
        Rep: Report "RPT SVS T Dec";
    begin
        Clear7(Report::"RPT SVS T Dec");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dec");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '12.5');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '12.5');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HDec(var RP: TestRequestPage "RPT SVS T Dec")
    var
        V: Decimal;
    begin
        V := 12.5;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDat')]
    procedure TDat_Static()
    var
        Rep: Report "RPT SVS T Dat";
    begin
        Clear7(Report::"RPT SVS T Dat");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dat");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Dat", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '2025-03-15');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '2025-03-15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDat')]
    procedure TDat_Variable()
    var
        Rep: Report "RPT SVS T Dat";
    begin
        Clear7(Report::"RPT SVS T Dat");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dat");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '2025-03-15');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '2025-03-15');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HDat(var RP: TestRequestPage "RPT SVS T Dat")
    var
        V: Date;
    begin
        V := 20250315D;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDtm')]
    procedure TDtm_Static()
    var
        Rep: Report "RPT SVS T Dtm";
    begin
        Clear7(Report::"RPT SVS T Dtm");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dtm");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Dtm", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', Format(CreateDateTime(20250315D, 101100T), 0, 9));
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', Format(CreateDateTime(20250315D, 101100T), 0, 9));
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDtm')]
    procedure TDtm_Variable()
    var
        Rep: Report "RPT SVS T Dtm";
    begin
        Clear7(Report::"RPT SVS T Dtm");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dtm");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', Format(CreateDateTime(20250315D, 101100T), 0, 9));
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', Format(CreateDateTime(20250315D, 101100T), 0, 9));
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HDtm(var RP: TestRequestPage "RPT SVS T Dtm")
    var
        V: DateTime;
    begin
        V := CreateDateTime(20250315D, 101112T);
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HTim')]
    procedure TTim_Static()
    var
        Rep: Report "RPT SVS T Tim";
    begin
        Clear7(Report::"RPT SVS T Tim");
        Commit();
        Report.RunModal(Report::"RPT SVS T Tim");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Tim", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '10:11:12');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '10:11:12');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HTim')]
    procedure TTim_Variable()
    var
        Rep: Report "RPT SVS T Tim";
    begin
        Clear7(Report::"RPT SVS T Tim");
        Commit();
        Report.RunModal(Report::"RPT SVS T Tim");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '10:11:12');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '10:11:12');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HTim(var RP: TestRequestPage "RPT SVS T Tim")
    var
        V: Time;
    begin
        V := 101112T;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HGui')]
    procedure TGui_Static()
    var
        Rep: Report "RPT SVS T Gui";
    begin
        Clear7(Report::"RPT SVS T Gui");
        Commit();
        Report.RunModal(Report::"RPT SVS T Gui");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Gui", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '{11111111-2222-3333-4444-555555555555}');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '{11111111-2222-3333-4444-555555555555}');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HGui')]
    procedure TGui_Variable()
    var
        Rep: Report "RPT SVS T Gui";
    begin
        Clear7(Report::"RPT SVS T Gui");
        Commit();
        Report.RunModal(Report::"RPT SVS T Gui");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '{11111111-2222-3333-4444-555555555555}');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '{11111111-2222-3333-4444-555555555555}');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HGui(var RP: TestRequestPage "RPT SVS T Gui")
    var
        V: Guid;
    begin
        Evaluate(V, '{11111111-2222-3333-4444-555555555555}');
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HCod')]
    procedure TCod_Static()
    var
        Rep: Report "RPT SVS T Cod";
    begin
        Clear7(Report::"RPT SVS T Cod");
        Commit();
        Report.RunModal(Report::"RPT SVS T Cod");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Cod", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'ABC');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', 'ABC');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HCod')]
    procedure TCod_Variable()
    var
        Rep: Report "RPT SVS T Cod";
    begin
        Clear7(Report::"RPT SVS T Cod");
        Commit();
        Report.RunModal(Report::"RPT SVS T Cod");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'ABC');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', 'ABC');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HCod(var RP: TestRequestPage "RPT SVS T Cod")
    var
        V: Code[20];
    begin
        V := 'ABC';
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HOpt')]
    procedure TOpt_Static()
    var
        Rep: Report "RPT SVS T Opt";
    begin
        Clear7(Report::"RPT SVS T Opt");
        Commit();
        Report.RunModal(Report::"RPT SVS T Opt");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Opt", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HOpt')]
    procedure TOpt_Variable()
    var
        Rep: Report "RPT SVS T Opt";
    begin
        Clear7(Report::"RPT SVS T Opt");
        Commit();
        Report.RunModal(Report::"RPT SVS T Opt");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HOpt(var RP: TestRequestPage "RPT SVS T Opt")
    var
        V: Option First,Second,Third;
    begin
        V := V::Second;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HEnu')]
    procedure TEnu_Static()
    var
        Rep: Report "RPT SVS T Enu";
    begin
        Clear7(Report::"RPT SVS T Enu");
        Commit();
        Report.RunModal(Report::"RPT SVS T Enu");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Enu", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HEnu')]
    procedure TEnu_Variable()
    var
        Rep: Report "RPT SVS T Enu";
    begin
        Clear7(Report::"RPT SVS T Enu");
        Commit();
        Report.RunModal(Report::"RPT SVS T Enu");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HEnu(var RP: TestRequestPage "RPT SVS T Enu")
    var
        V: Enum "RPT SVS Kind";
    begin
        V := Enum::"RPT SVS Kind"::Beta;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HBig')]
    procedure TBig_Static()
    var
        Rep: Report "RPT SVS T Big";
    begin
        Clear7(Report::"RPT SVS T Big");
        Commit();
        Report.RunModal(Report::"RPT SVS T Big");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Big", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '5000000000');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '5000000000');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HBig')]
    procedure TBig_Variable()
    var
        Rep: Report "RPT SVS T Big";
    begin
        Clear7(Report::"RPT SVS T Big");
        Commit();
        Report.RunModal(Report::"RPT SVS T Big");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '5000000000');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '5000000000');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HBig(var RP: TestRequestPage "RPT SVS T Big")
    var
        V: BigInteger;
    begin
        V := 5000000000L;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDur')]
    procedure TDur_Static()
    var
        Rep: Report "RPT SVS T Dur";
    begin
        Clear7(Report::"RPT SVS T Dur");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dur");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Dur", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'P0DT0H1M30.0S');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', 'P0DT0H1M30.0S');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDur')]
    procedure TDur_Variable()
    var
        Rep: Report "RPT SVS T Dur";
    begin
        Clear7(Report::"RPT SVS T Dur");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dur");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', 'P0DT0H1M30.0S');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', 'P0DT0H1M30.0S');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HDur(var RP: TestRequestPage "RPT SVS T Dur")
    var
        V: Duration;
    begin
        V := 90000;
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HDfm')]
    procedure TDfm_Static()
    var
        Rep: Report "RPT SVS T Dfm";
    begin
        Clear7(Report::"RPT SVS T Dfm");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dfm");
        Log.Flush(Observer, 'save');
        Commit();
        Report.RunModal(Report::"RPT SVS T Dfm", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1M');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1M');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HDfm')]
    procedure TDfm_Variable()
    var
        Rep: Report "RPT SVS T Dfm";
    begin
        Clear7(Report::"RPT SVS T Dfm");
        Commit();
        Report.RunModal(Report::"RPT SVS T Dfm");
        Log.Flush(Observer, 'save');
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '1');
        Observer.Expect('save run sees', '1M');
        Observer.Expect('next entries', '1');
        Observer.Expect('next run sees', '1M');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HDfm(var RP: TestRequestPage "RPT SVS T Dfm")
    var
        V: DateFormula;
    begin
        Evaluate(V, '<1M>');
        RP.Val.SetValue(V);
        RP.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_StaticNoPage()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Log.Flush(Observer, 'save');
        
        Commit();
        Report.RunModal(Report::"RPT SVS Filter", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '2');
        Observer.Expect('save filter', '2..3');
        Observer.Expect('save count', '2');
        Observer.Expect('next entries', '2');
        Observer.Expect('next filter', '2..3');
        Observer.Expect('next count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_StaticNoPage_Rows()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Observer.Observe('rows after save', Rows(Report::"RPT SVS Filter"));
        
        Commit();
        Report.RunModal(Report::"RPT SVS Filter", false);
        Observer.Expect('rows after save', '1');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_VariableNoPage()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Log.Flush(Observer, 'save');
        
        Commit();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '2');
        Observer.Expect('save filter', '2..3');
        Observer.Expect('save count', '2');
        Observer.Expect('next entries', '2');
        Observer.Expect('next filter', '2..3');
        Observer.Expect('next count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_Execute()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Log.Flush(Observer, 'save');
        
        Commit();
        Rep.Execute('');
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '2');
        Observer.Expect('save filter', '2..3');
        Observer.Expect('save count', '2');
        Observer.Expect('next entries', '2');
        Observer.Expect('next filter', '2..3');
        Observer.Expect('next count', '2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_DeleteAll_NoPage()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Log.Flush(Observer, 'save');
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '2');
        Observer.Expect('save filter', '2..3');
        Observer.Expect('save count', '2');
        Observer.Expect('next entries', '2');
        Observer.Expect('next filter', '');
        Observer.Expect('next count', '2000000001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HF')]
    procedure Filter_DeleteOne_NoPage()
    var
        Rep: Report "RPT SVS Filter";
    begin
        Clear7(Report::"RPT SVS Filter");
        Commit();
        Report.RunModal(Report::"RPT SVS Filter");
        Log.Flush(Observer, 'save');
        DeleteOneByOne(Report::"RPT SVS Filter", false);
        Commit();
        Report.RunModal(Report::"RPT SVS Filter", false);
        Log.Flush(Observer, 'next');
        Observer.Expect('save entries', '2');
        Observer.Expect('save filter', '2..3');
        Observer.Expect('save count', '2');
        Observer.Expect('next entries', '2');
        Observer.Expect('next filter', '');
        Observer.Expect('next count', '2000000001');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure HF(var RP: TestRequestPage "RPT SVS Filter")
    begin
        RP.Num.SetFilter(Number, '2..3');
        RP.OK().Invoke();
    end;
}
