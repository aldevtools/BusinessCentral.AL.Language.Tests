// Probe (al-runner issue 11500): the request page matrix, a second open of the request page.
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94340 - 94375
// BC versions: 27, 28, 29

codeunit 94344 "LT RQM Reopen Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";
        Mode: Text;
        Opens: Integer;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure SecondOpenOfEmptyPage()
    begin
        Trace.Reset();
        Mode := 'SecondOpenOfEmptyPage';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        Trace.Add('reopen');
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set COth ok;CTx=o0;COth=w;query tx=o0 oth=w i=5 rw=rw1 g=g0 ro=r0 rows=0;reopen;CTx=;COth=;CI=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure SecondOpenWithRow()
    begin
        Trace.Reset();
        Mode := 'SecondOpenWithRow';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        Trace.Add('reopen');
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;SRC;set COth ok;CTx=o0;COth=w;query tx=o0 oth=w i=5 rw=rw1 g=g0 ro=r0 rows=1;reopen;SRC;CTx=o0;COth=p0;CI=5;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [RequestPageHandler]
    procedure H_Empty(var Page: TestRequestPage "LT RQM Empty")
    begin
        case Mode of
            'SecondOpenOfEmptyPage':
                begin
                    Opens += 1;
                    if Opens = 1 then begin
                        if not Try1(Page) then
                            Trace.Add('set COth ERR ' + GetLastErrorText());
                        if not Try2(Page) then
                            Trace.Add('CTx ERR ' + GetLastErrorText());
                        if not Try3(Page) then
                            Trace.Add('COth ERR ' + GetLastErrorText());
                        Page.OK().Invoke();
                    end else begin
                        if not Try2(Page) then
                            Trace.Add('CTx ERR ' + GetLastErrorText());
                        if not Try3(Page) then
                            Trace.Add('COth ERR ' + GetLastErrorText());
                        if not Try4(Page) then
                            Trace.Add('CI ERR ' + GetLastErrorText());
                        Page.OK().Invoke();
                    end;
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Rows(var Page: TestRequestPage "LT RQM Rows")
    begin
        case Mode of
            'SecondOpenWithRow':
                begin
                    Opens += 1;
                    if Opens = 1 then begin
                        if not Try5(Page) then
                            Trace.Add('set COth ERR ' + GetLastErrorText());
                        if not Try6(Page) then
                            Trace.Add('CTx ERR ' + GetLastErrorText());
                        if not Try7(Page) then
                            Trace.Add('COth ERR ' + GetLastErrorText());
                        Page.OK().Invoke();
                    end else begin
                        if not Try6(Page) then
                            Trace.Add('CTx ERR ' + GetLastErrorText());
                        if not Try7(Page) then
                            Trace.Add('COth ERR ' + GetLastErrorText());
                        if not Try8(Page) then
                            Trace.Add('CI ERR ' + GetLastErrorText());
                        Page.OK().Invoke();
                    end;
                end;
        end;
    end;

    [TryFunction]
    local procedure Try1(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try2(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try3(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try4(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try5(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try6(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try7(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try8(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    local procedure AssertTrace(Expected: Text)
    var
        Actual: Text;
    begin
        Actual := Trace.Joined();
        if Actual <> Expected then
            Error('expected <%1>, got <%2>', Expected, Actual);
    end;
}
