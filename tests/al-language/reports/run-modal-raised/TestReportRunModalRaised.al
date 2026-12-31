// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/reportinstance-runmodal-method
// Scope: in-scope
// Fixtures used: local log codeunit 53802, reports 53800 to 53802, table 53800 (temporary variable of report 53800)
// local object: the reports and their log belong to this topic only.
// What a report variable holds after its report failed. BC measured, session language 1033:
//   1. RunModal raises an error: the variable holds a new instance. OnInitReport runs again at the next use;
//      procedure and init globals, temporary record, table view, Language and UseRequestPage are gone.
//   2. Run raises an error: a new instance too. Execute raises an error: the instance is kept and counts as run.
//   3. A normal end, CurrReport.Quit and a cancelled request page of RunModal keep the instance.
//   4. A parameter by value shares the new instance with the caller. A variable assigned before the RunModal keeps
//      the old values. In an array only the element that ran is new. A bare RunModal() in the report keeps it.
// Log entries: "I<n>" = n-th OnInitReport; "P" = OnPreReport with the globals; "F[..]" = the filter in
// OnPreDataItem; "D<n>" = OnAfterGetRecord; "H" = request page handler; "|" = end of the failing step;
// "e=", "E1=" to "E3=" = the error text of a start; "lang=" and "page=" = Language and UseRequestPage read.
// Not measured: other session languages; SaveAs and Print; a static RunModal; a report extension; a report
// variable as a return value; a by-value parameter or assigned variable with Execute; other error places of Run and
// Execute than OnPreReport and the data item.

codeunit 53802 "LT RMR Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Ending: Integer;
        Inits: Integer;
        Cancelling: Boolean;

    // NewEnding: 0 = normal end, else the place that fails (1 OnPreReport, 2 data item, 3 CurrReport.Quit,
    // 4 cancelled request page, 11 and higher: see the triggers of report "LT RMR Report B").
    procedure Reset(NewEnding: Integer)
    begin
        Entries := '';
        Ending := NewEnding;
        Inits := 0;
        Cancelling := false;
    end;

    procedure SetCancel(NewCancelling: Boolean)
    begin
        Cancelling := NewCancelling;
    end;

    procedure Cancel(): Boolean
    begin
        exit(Cancelling);
    end;

    procedure At(Place: Integer)
    begin
        if Ending = Place then
            Error('E%1', Place);
    end;

    procedure GetEnding(): Integer
    begin
        exit(Ending);
    end;

    procedure Off()
    begin
        Ending := 0;
        Cancelling := false;
        Add('|');
    end;

    procedure NextInit(): Integer
    begin
        Inits += 1;
        exit(Inits);
    end;

    procedure Add(Part: Text)
    begin
        Entries += Part + ';';
    end;

    procedure Get(): Text
    begin
        exit(Entries);
    end;
}

table 53800 "LT RMR Tmp"
{
    fields
    {
        field(1; K; Integer) { }
    }
}

report 53800 "LT RMR Report A"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 3));

            trigger OnPreDataItem()
            begin
                Log.Add('F[' + I.GetFilter(Number) + ']');
            end;

            trigger OnAfterGetRecord()
            begin
                Log.Add('D' + Format(I.Number));
                Log.At(2);
            end;
        }
    }

    trigger OnInitReport()
    begin
        ByInit := Log.NextInit();
        Log.Add('I' + Format(ByInit));
    end;

    trigger OnPreReport()
    begin
        Log.Add('P(' + State() + ')');
        Log.At(1);
        if Log.GetEnding() = 3 then
            CurrReport.Quit();
    end;

    var
        Tmp: Record "LT RMR Tmp" temporary;
        Log: Codeunit "LT RMR Log";
        ByInit: Integer;
        ByProc: Integer;

    procedure SetProc(N: Integer)
    begin
        ByProc := N;
        Tmp.K := N;
        Tmp.Insert();
    end;

    procedure State(): Text
    begin
        exit('proc=' + Format(ByProc) + ' init=' + Format(ByInit) + ' tmp=' + Format(Tmp.Count()) + ' k=' + Format(Tmp.K));
    end;
}

report 53801 "LT RMR Report B"
{
    ProcessingOnly = true;
    UseSystemPrinter = true;

    dataset
    {
        dataitem(I; Integer)
        {
            DataItemTableView = where(Number = filter(1 .. 2));

            trigger OnPreDataItem()
            begin
                Log.At(11);
            end;

            trigger OnAfterGetRecord()
            var
                Zero: Integer;
            begin
                Log.Add('D' + Format(I.Number));
                if Log.GetEnding() = 21 then
                    Zero := 1 div Zero;
            end;

            trigger OnPostDataItem()
            begin
                Log.At(12);
            end;
        }
    }

    requestpage
    {
        trigger OnInit()
        begin
            Log.At(20);
        end;

        trigger OnOpenPage()
        begin
            Log.At(14);
        end;

        trigger OnQueryClosePage(CloseAction: Action): Boolean
        begin
            Log.At(15);
            exit(true);
        end;

        trigger OnClosePage()
        begin
            Log.At(16);
        end;
    }

    trigger OnInitReport()
    begin
        ByInit := Log.NextInit();
        Log.Add('I' + Format(ByInit));
        Log.At(19);
    end;

    trigger OnPreReport()
    begin
        Log.Add('P' + State());
        Log.At(1);
    end;

    trigger OnPostReport()
    begin
        Log.At(13);
    end;

    var
        Log: Codeunit "LT RMR Log";
        ByInit: Integer;
        ByProc: Integer;

    procedure SetProc(N: Integer)
    begin
        ByProc := N;
    end;

    procedure State(): Text
    begin
        exit('(' + Format(ByProc) + ',' + Format(ByInit) + ')');
    end;

    procedure BareRunModal()
    begin
        RunModal();
    end;
}

report 53802 "LT RMR Saved"
{
    ProcessingOnly = true;
    UsageCategory = None;

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(Qty; Qty)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        Qty: Integer;
        Fail: Boolean;

    trigger OnPreReport()
    begin
        if Fail then
            Error('stop');
    end;

    procedure SetFail(NewFail: Boolean)
    begin
        Fail := NewFail;
    end;

    procedure GetQty(): Integer
    begin
        exit(Qty);
    end;
}

codeunit 53800 "Test Report RunModal Raised"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT RMR Log";
        Storing: Boolean;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_ErrorInPreReport_NextUseIsNewInstance()
    begin
        StateCell('M', 1, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_ErrorInPreReport_SecondStartShowsPage()
    begin
        StateCell('M', 1, false, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);|;I2;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_ErrorInDataItem_NextUseIsNewInstance()
    begin
        StateCell('M', 2, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);F[2];D2;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_ErrorInDataItem_SecondStartShowsPage()
    begin
        StateCell('M', 2, false, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);F[2];D2;|;I2;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_ErrorInTryFunction_NewInstance()
    begin
        StateCell('M', 1, true, true);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);E1=E1;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_NormalEnd_KeepsInstance()
    begin
        StateCell('M', 0, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);F[2];D2;|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E2=The object has been run. Use the function CLEAR(Report).;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_Quit_KeepsInstance()
    begin
        StateCell('M', 3, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E2=The object has been run. Use the function CLEAR(Report).;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure RunModal_Cancel_KeepsInstance()
    begin
        StateCell('M', 4, true, false);
        AssertLog('I1;H;|;lang=1031;proc=5 init=1 tmp=1 k=5;page=true;E2=The object has been run. Use the function CLEAR(Report).;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure Run_ErrorInPreReport_NewInstance()
    begin
        StateCell('R', 1, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;I3;lang=-1;proc=0 init=3 tmp=0 k=0;page=true;H;P(proc=0 init=3 tmp=0 k=0);F[];D1;D2;D3;');
    end;

    [Test]
    [HandlerFunctions('PageA')]
    procedure Run_ErrorInDataItem_NewInstance()
    begin
        StateCell('R', 2, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);F[2];D2;|;I2;lang=-1;proc=0 init=2 tmp=0 k=0;page=true;H;P(proc=0 init=2 tmp=0 k=0);F[];D1;D2;D3;|;I3;lang=-1;proc=0 init=3 tmp=0 k=0;page=true;H;P(proc=0 init=3 tmp=0 k=0);F[];D1;D2;D3;');
    end;

    [Test]
    procedure Execute_ErrorInPreReport_KeepsInstance()
    begin
        StateCell('E', 1, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E2=The object has been run. Use the function CLEAR(Report).;|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    procedure Execute_ErrorInDataItem_KeepsInstance()
    begin
        StateCell('E', 2, true, false);
        AssertLog('I1;P(proc=5 init=1 tmp=1 k=5);F[2];D2;|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E2=The object has been run. Use the function CLEAR(Report).;|;lang=1031;proc=5 init=1 tmp=1 k=5;page=false;E3=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInPreDataItem()
    begin
        PlaceCell(11, true);
        AssertLog('I1;H;P(5,1);e=E11;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInPostDataItem()
    begin
        PlaceCell(12, true);
        AssertLog('I1;H;P(5,1);D1;D2;e=E12;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInPostReport()
    begin
        PlaceCell(13, true);
        AssertLog('I1;H;P(5,1);D1;D2;e=E13;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_DivideByZeroInDataItem()
    begin
        PlaceCell(21, true);
        AssertLog('I1;H;P(5,1);D1;e=Attempted to divide by zero.;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInOpenPage()
    begin
        PlaceCell(14, true);
        AssertLog('I1;e=E14;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInQueryClosePage()
    begin
        PlaceCell(15, true);
        AssertLog('I1;H;e=Unhandled UI: Message E15;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInClosePage()
    begin
        PlaceCell(16, true);
        AssertLog('I1;H;e=One or more errors occurred while closing the page.\\E16;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ErrorInHandler()
    begin
        PlaceCell(17, true);
        AssertLog('I1;H;e=E17;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    procedure RunModal_NoHandler()
    var
        R: Report "LT RMR Report B";
    begin
        Log.Reset(0);
        R.SetProc(5);
        asserterror R.RunModal();
        Log.Off();
        Log.Add(R.State());
        AssertLog('I1;|;I2;(0,2);');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_FirstUse_ErrorInPreReport()
    begin
        PlaceCell(1, false);
        AssertLog('I1;H;P(0,1);e=E1;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_ProcFirst_ErrorInPreReport()
    begin
        PlaceCell(1, true);
        AssertLog('I1;H;P(5,1);e=E1;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_FirstUse_ErrorInInitReport()
    begin
        PlaceCell(19, false);
        AssertLog('I1;e=E19;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_FirstUse_ErrorInPageOnInit()
    begin
        PlaceCell(20, false);
        AssertLog('I1;e=E20;|;I2;(0,2);H;P(0,2);D1;D2;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_Error_ByValueParameter_CallerIsNew()
    var
        R: Report "LT RMR Report B";
    begin
        Log.Reset(1);
        R.SetProc(5);
        ByValue(R, true);
        Log.Off();
        Log.Add('caller' + R.State());
        if not GoB(R) then
            Log.Add('E=' + GetLastErrorText());
        Log.Add('caller' + R.State());
        AssertLog('I1;H;P(5,1);I2;callee(0,2);|;caller(0,2);H;P(0,2);D1;D2;caller(0,2);');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure Run_Error_ByValueParameter_CallerIsNew()
    var
        R: Report "LT RMR Report B";
    begin
        Log.Reset(1);
        R.SetProc(5);
        ByValue(R, false);
        Log.Off();
        Log.Add('caller' + R.State());
        if not GoB(R) then
            Log.Add('E=' + GetLastErrorText());
        Log.Add('caller' + R.State());
        AssertLog('I1;H;P(5,1);I2;callee(0,2);|;caller(0,2);H;P(0,2);D1;D2;caller(0,2);');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_Error_AssignedVariableKeepsOld()
    var
        R: Report "LT RMR Report B";
        Other: Report "LT RMR Report B";
    begin
        Log.Reset(1);
        R.SetProc(5);
        Other := R;
        asserterror R.RunModal();
        Log.Off();
        Log.Add('other' + Other.State());
        Log.Add('own' + R.State());
        if not GoB(Other) then
            Log.Add('E=' + GetLastErrorText());
        AssertLog('I1;H;P(5,1);|;other(5,1);I2;own(0,2);E=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure RunModal_Error_ArrayElement()
    var
        R: array[2] of Report "LT RMR Report B";
    begin
        Log.Reset(1);
        R[1].SetProc(4);
        R[2].SetProc(5);
        asserterror R[2].RunModal();
        Log.Off();
        Log.Add('one' + R[1].State());
        Log.Add('two' + R[2].State());
        AssertLog('I1;I2;H;P(5,2);|;one(4,1);I3;two(0,3);');
    end;

    [Test]
    [HandlerFunctions('PageB')]
    procedure BareRunModal_Error_KeepsInstance()
    var
        R: Report "LT RMR Report B";
    begin
        Log.Reset(1);
        R.SetProc(5);
        asserterror R.BareRunModal();
        Log.Off();
        Log.Add(R.State());
        if not GoB(R) then
            Log.Add('E=' + GetLastErrorText());
        AssertLog('I1;H;P(5,1);|;(5,1);E=The object has been run. Use the function CLEAR(Report).;');
    end;

    [Test]
    [HandlerFunctions('PageSaved')]
    procedure RunModal_Error_SavedValues_ReadThenDelete()
    var
        R: Report "LT RMR Saved";
    begin
        Store();
        R.UseRequestPage(false);
        R.SetFail(true);
        asserterror R.RunModal();
        Log.Add('q1=' + Format(R.GetQty()));
        DeleteRows();
        R.SetFail(false);
        if not GoSaved(R) then
            Log.Add('E2=' + GetLastErrorText());
        Log.Add('q2=' + Format(R.GetQty()));
        AssertLog('q1=7;H7;q2=7;');
    end;

    [Test]
    [HandlerFunctions('PageSaved')]
    procedure RunModal_Error_SavedValues_DeleteThenRead()
    var
        R: Report "LT RMR Saved";
    begin
        Store();
        R.UseRequestPage(false);
        R.SetFail(true);
        asserterror R.RunModal();
        DeleteRows();
        Log.Add('q1=' + Format(R.GetQty()));
        if not GoSaved(R) then
            Log.Add('E2=' + GetLastErrorText());
        Log.Add('q2=' + Format(R.GetQty()));
        AssertLog('q1=0;H0;q2=0;');
    end;

    [Test]
    [HandlerFunctions('PageSaved')]
    procedure RunModal_Error_SavedValues_PageOffAgain()
    var
        R: Report "LT RMR Saved";
    begin
        Store();
        R.UseRequestPage(false);
        R.SetFail(true);
        asserterror R.RunModal();
        Log.Add('q1=' + Format(R.GetQty()));
        DeleteRows();
        R.UseRequestPage(false);
        if not GoSaved(R) then
            Log.Add('E2=' + GetLastErrorText());
        Log.Add('q2=' + Format(R.GetQty()));
        AssertLog('q1=7;q2=7;');
    end;

    // How: R = Run, M = RunModal, E = Execute.
    local procedure StateCell(How: Text; Ending: Integer; ReadFirst: Boolean; ByTry: Boolean)
    var
        Num: Record Integer;
        R: Report "LT RMR Report A";
    begin
        Log.Reset(Ending);
        Log.SetCancel(Ending = 4);
        R.UseRequestPage(Ending = 4);
        Num.SetRange(Number, 2);
        R.SetTableView(Num);
        R.SetProc(5);
        R.Language := 1031;
        if (Ending in [1, 2]) and not ByTry then
            case How of
                'R':
                    asserterror R.Run();
                'M':
                    asserterror R.RunModal();
                'E':
                    asserterror R.Execute('');
            end
        else
            if not GoA(R, How) then
                Log.Add('E1=' + GetLastErrorText());
        Log.Off();
        if ReadFirst then
            ReadAll(R);
        if not GoA(R, How) then
            Log.Add('E2=' + GetLastErrorText());
        Log.Add('|');
        ReadAll(R);
        if not GoA(R, How) then
            Log.Add('E3=' + GetLastErrorText());
    end;

    // ProcFirst false: the RunModal is the first use of the variable.
    local procedure PlaceCell(Place: Integer; ProcFirst: Boolean)
    var
        R: Report "LT RMR Report B";
    begin
        Log.Reset(Place);
        if ProcFirst then
            R.SetProc(5);
        asserterror R.RunModal();
        Log.Add('e=' + GetLastErrorText());
        Log.Off();
        Log.Add(R.State());
        if not GoB(R) then
            Log.Add('E=' + GetLastErrorText());
    end;

    local procedure ReadAll(var R: Report "LT RMR Report A")
    begin
        Log.Add('lang=' + Format(R.Language()));
        Log.Add(R.State());
        Log.Add('page=' + Format(R.UseRequestPage(), 0, 9));
    end;

    local procedure ByValue(R: Report "LT RMR Report B"; Modal: Boolean)
    begin
        if Modal then
            asserterror R.RunModal()
        else
            asserterror R.Run();
        Log.Add('callee' + R.State());
    end;

    [TryFunction]
    local procedure GoA(var R: Report "LT RMR Report A"; How: Text)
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
    local procedure GoB(var R: Report "LT RMR Report B")
    begin
        R.RunModal();
    end;

    [TryFunction]
    local procedure GoSaved(var R: Report "LT RMR Saved")
    begin
        R.RunModal();
    end;

    // Stores Qty = 7 as the saved value of report "LT RMR Saved".
    local procedure Store()
    var
        Saved: Report "LT RMR Saved";
    begin
        Log.Reset(0);
        Storing := true;
        Saved.RunModal();
        Commit();
        Storing := false;
    end;

    local procedure DeleteRows()
    var
        ObjectOptions: Record "Object Options";
    begin
        ObjectOptions.SetRange("Object Type", ObjectOptions."Object Type"::Report);
        ObjectOptions.SetRange("Object ID", Report::"LT RMR Saved");
        ObjectOptions.DeleteAll();
        Commit();
    end;

    local procedure AssertLog(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.Get(), 'log of the report variable');
    end;

    [RequestPageHandler]
    procedure PageA(var P: TestRequestPage "LT RMR Report A")
    begin
        Log.Add('H');
        if Log.Cancel() then
            P.Cancel().Invoke()
        else
            P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageB(var P: TestRequestPage "LT RMR Report B")
    begin
        Log.Add('H');
        Log.At(17);
        P.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure PageSaved(var P: TestRequestPage "LT RMR Saved")
    begin
        if Storing then
            P.Qty.SetValue(7)
        else
            Log.Add('H' + P.Qty.Value());
        P.OK().Invoke();
    end;
}
