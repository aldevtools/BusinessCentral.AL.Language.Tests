// What a report data item sees and what a request page run gives back, on processing-only reports: request pages without
// fields or on a property window, SaveAs, nested and extended data items, a view that a trigger set before the item starts,
// and the same run with a permission set that does not grant the report. Each test compares the whole log that the triggers
// wrote and the text the call returned. BC 28.5 measured.
codeunit 99502 "QCL View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL VS State";
        Mock: Codeunit "Permissions Mock";
        HandlerRan: Boolean;
        Want: Text;

    [Test]
    [HandlerFunctions('Leave')]
    procedure Window_VarParams_SetFalse()
    begin
        Want := 'Open Yes;Query Yes;Pre Yes;Item Yes;Rec1 Yes;Rec2 Yes;ItemEnd Yes;Post Yes;err=ran;count 1 window Yes;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Main" id="99500"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Go('window', 'W-');
    end;

    [Test]
    [HandlerFunctions('LeaveNoPage')]
    procedure WindowProperty_Params()
    var
        Text: Text;
    begin
        Want := 'Query Yes;Pre Yes;Item Yes;Post Yes;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS No Page" id="99503"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Start('');
        Text := Report.RunRequestPage(Report::"QCL VS No Page");
        Done(Text);
    end;

    [Test]
    [HandlerFunctions('LeaveNoPage')]
    procedure WindowProperty_VarParams()
    var
        Rep: Report "QCL VS No Page";
        Text: Text;
    begin
        Want := 'Query Yes;Pre Yes;Item Yes;Post Yes;after Yes;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS No Page" id="99503"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Start('');
        Text := Rep.RunRequestPage();
        State.Log('after ' + Format(Rep.UseRequestPage()));
        Done(Text);
    end;

    [Test]
    procedure Save_Alone()
    var
        Blob: Codeunit "Temp Blob";
        Stream: OutStream;
    begin
        Want := 'o k=Id Yes f=;o1;o2;|';
        Start('');
        Blob.CreateOutStream(Stream);
        Report.SaveAs(Report::"QCL VS Other", '', ReportFormat::Xml, Stream);
        Done('');
    end;

    // ---- datasets and properties
    [Test]
    [HandlerFunctions('LeaveNested')]
    procedure Nested_Params()
    begin
        Want := 'Pre;Item k=Id f=;Rec1;Rec2;Parent1;Child k=Id f=;Child1;Parent2;Child k=Id f=;Child2;Post;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Nested" id="99504"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Parent">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Child">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Nested('');
    end;

    [Test]
    [HandlerFunctions('LeaveNested')]
    procedure Nested_Range_Item()
    begin
        Want := 'Pre;Item k=Id f=;Rec1;Rec2;Parent1;Child k=Id f=;Child1;Parent2;Child k=Id f=;Child2;Post;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Nested" id="99504"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Parent">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Child">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Nested('range-item');
    end;

    [Test]
    [HandlerFunctions('LeaveNested')]
    procedure Nested_Range_Child()
    begin
        Want := 'Pre;Item k=Id f=;Rec1;Rec2;Parent1;Child k=Id f=Name: A;Parent2;Child k=Id f=Name: A;Child2;Post;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Nested" id="99504"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Parent">VERSION(1) SORTING(Field1)</DataItem><DataItem name="Child">VERSION(1) SORTING(Field1) WHERE(Field2=1(A))</DataItem></DataItems></ReportParameters>';
        Nested('range-child');
    end;

    [Test]
    [HandlerFunctions('LeaveAdded')]
    procedure Added_Params()
    begin
        Want := 'Pre;ExtPre;Rec1;AddedChild1;Rec2;AddedChild2;Post;ExtPost;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Added" id="99505"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem><DataItem name="AddedChild">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Added('');
    end;

    [Test]
    [HandlerFunctions('LeaveRegion')]
    procedure Region_Params()
    var
        Text: Text;
    begin
        Want := 'Query 1.234,5;Pre 1.234,5 de-DE;Rec 1.234,5 de-DE;Rec 1.234,5 de-DE;Post 1.234,5 de-DE;after 1,234.5;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VS Region" id="99506"><DataItems><DataItem name="Row">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Start('');
        Text := Report.RunRequestPage(Report::"QCL VS Region");
        State.Log('after ' + Format(1234.5));
        Done(Text);
    end;

    // P: RunRequestPage(Id). W: on a variable, W- and W+ after UseRequestPage(false) and (true). R: RunModal(Id). V: on a variable.
    local procedure Go(Form: Text; How: Text)
    var
        Rep: Report "QCL VS Main";
        Text: Text;
    begin
        Start(Form);
        if StrPos(How, '-') > 0 then
            Rep.UseRequestPage(false);
        if StrPos(How, '+') > 0 then
            Rep.UseRequestPage(true);
        asserterror
        begin
            case CopyStr(How, 1, 1) of
                'P':
                    Text := Report.RunRequestPage(Report::"QCL VS Main");
                'W':
                    Text := Rep.RunRequestPage();
                'R':
                    Report.RunModal(Report::"QCL VS Main");
                'V':
                    Rep.RunModal();
            end;
            Error('ran');
        end;
        State.Log('err=' + GetLastErrorText());
        if CopyStr(How, 1, 1) in ['W', 'V'] then
            State.Log('count ' + Format(Rep.GetCount()) + ' window ' + Format(Rep.UseRequestPage()));
        Done(Text);
    end;

    local procedure Again(Which: Integer)
    var
        Rep: Report "QCL VS Main";
        Text: Text;
    begin
        Start('');
        Text := Rep.RunRequestPage();
        asserterror
        begin
            case Which of
                1:
                    Rep.RunModal();
                2:
                    Text := Rep.RunRequestPage();
                3:
                    Rep.Execute('');
            end;
            Error('ran');
        end;
        State.Log('err=' + GetLastErrorText());
        Done(Text);
    end;

    local procedure Nested(Form: Text)
    begin
        Start(Form);
        Done(Report.RunRequestPage(Report::"QCL VS Nested"));
    end;

    local procedure Added(Form: Text)
    begin
        Start(Form);
        Done(Report.RunRequestPage(Report::"QCL VS Added"));
    end;

    // T and U: as W and V, on a variable a procedure call used before the permissions were lowered.
    local procedure Lowered(SetName: Code[20]; How: Text; Closes: Boolean)
    var
        Rep: Report "QCL VS Main";
        Text: Text;
        ErrorText: Text;
        ErrorCode: Text;
        WasStarted: Boolean;
    begin
        Start('');
        State.Start('', Closes);
        HandlerRan := false;
        if How in ['T', 'U'] then
            Rep.GetCount();
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet(SetName);
        asserterror
        begin
            case How of
                'P':
                    Text := Report.RunRequestPage(Report::"QCL VS Main");
                'W', 'T':
                    Text := Rep.RunRequestPage();
                'R':
                    Report.RunModal(Report::"QCL VS Main");
                'U':
                    Rep.RunModal();
                'N':
                    Text := ParamsOfNew();
                'M':
                    ModalOfNew();
            end;
            Error('ran');
        end;
        ErrorText := GetLastErrorText();
        ErrorCode := GetLastErrorCode();
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
        State.Log('handler ' + Format(HandlerRan) + ' err=' + ErrorText + ' code=' + ErrorCode);
        if not HandlerRan then
            Report.RunModal(Report::"QCL VS Main");
        Done(Text);
    end;

    // The report variable is made after the permissions were lowered.
    local procedure ParamsOfNew(): Text
    var
        Rep: Report "QCL VS Main";
    begin
        exit(Rep.RunRequestPage());
    end;

    local procedure ModalOfNew()
    var
        Rep: Report "QCL VS Main";
    begin
        Rep.RunModal();
    end;

    local procedure Start(Form: Text)
    var
        Row: Record "QCL VS Row";
    begin
        State.Start(Form, false);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'A';
        Row.Insert();
        Commit();
    end;

    local procedure Done(Parameters: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.GetTrace(), Parameters), 'What BC did');
    end;

    [RequestPageHandler]
    procedure Leave(var R: TestRequestPage "QCL VS Main")
    begin
    end;

    [RequestPageHandler]
    procedure LeaveOnce(var R: TestRequestPage "QCL VS Main")
    begin
        HandlerRan := true;
    end;

    [RequestPageHandler]
    procedure LeaveNoPage(var R: TestRequestPage "QCL VS No Page")
    begin
    end;

    [RequestPageHandler]
    procedure LeaveProcess(var R: TestRequestPage "QCL VS Process")
    begin
    end;

    [RequestPageHandler]
    procedure LeaveNested(var R: TestRequestPage "QCL VS Nested")
    begin
    end;

    [RequestPageHandler]
    procedure LeaveAdded(var R: TestRequestPage "QCL VS Added")
    begin
    end;

    [RequestPageHandler]
    procedure LeaveRegion(var R: TestRequestPage "QCL VS Region")
    begin
    end;

    [Test]
    [HandlerFunctions('OkC')]
    procedure Closed_Ok_SetFalse()
    begin
        Want := 'Open Yes;Query Yes;after Yes;';
        ClosedC(1);
    end;

    [Test]
    [HandlerFunctions('CancelC')]
    procedure Closed_Cancel_SetFalse()
    begin
        Want := 'Open Yes;Query Yes;after Yes;';
        ClosedC(1);
    end;

    [Test]
    procedure View_Key()
    begin
        Want := 'k=Name No g=0 m=No f=;1;2;';
        ViewC('key');
    end;

    [Test]
    procedure View_Mark()
    begin
        Want := 'k=Name No g=0 m=No f=;1;2;';
        ViewC('mark');
    end;

    [Test]
    procedure View_Group()
    begin
        Want := 'k=Name No g=0 m=No f=;1;2;';
        ViewC('group');
    end;

    [Test]
    procedure View_Key_Caller()
    var
        Row: Record "QCL VS Row";
        Rep: Report "QCL VS View";
    begin
        Want := 'k=Name No g=0 m=No f=Name: A..B;1;2;';
        StartC('key');
        Row.SetCurrentKey(Name);
        Row.SetRange(Name, 'A', 'B');
        Rep.SetTableView(Row);
        Rep.UseRequestPage(false);
        Rep.RunModal();
        DoneC();
    end;

    [Test]
    procedure Denied_Codeunit()
    begin
        Want := 'started Yes err=ran;';
        LoweredC(1);
    end;

    [Test]
    procedure Denied_Run_NoPage()
    begin
        Want := 'k=Name No g=0 m=No f=;1;2;started Yes err=ran;';
        LoweredC(2);
    end;

    [Test]
    procedure Denied_VarRun_NoPage()
    begin
        Want := 'k=Name No g=0 m=No f=;1;2;started Yes err=ran;';
        LoweredC(3);
    end;

    local procedure ClosedC(Setting: Integer)
    var
        Rep: Report "QCL VS Main";
        Text: Text;
    begin
        StartC('window');
        State.Start('window', true);
        if Setting = 1 then
            Rep.UseRequestPage(false);
        Text := Rep.RunRequestPage();
        State.Log('after ' + Format(Rep.UseRequestPage()));
        DoneC();
    end;

    local procedure ViewC(Form: Text)
    begin
        StartC(Form);
        Report.RunModal(Report::"QCL VS View", false);
        DoneC();
    end;

    local procedure LoweredC(Which: Integer)
    var
        Rep: Report "QCL VS View";
        WasStarted: Boolean;
        ErrorText: Text;
    begin
        StartC('');
        WasStarted := Mock.IsStarted();
        if not WasStarted then
            Mock.Start();
        Mock.ClearAssignments();
        Mock.SetExactPermissionSet('QCL VS No Report');
        asserterror
        begin
            case Which of
                1:
                    Codeunit.Run(Codeunit::"QCL VS Target");
                2:
                    Report.Run(Report::"QCL VS View", false);
                3:
                    begin
                        Rep.UseRequestPage(false);
                        Rep.RunModal();
                    end;
            end;
            Error('ran');
        end;
        ErrorText := GetLastErrorText();
        Mock.ClearAssignments();
        if not WasStarted then
            Mock.Stop();
        State.Log('started ' + Format(WasStarted) + ' err=' + ErrorText);
        DoneC();
    end;

    local procedure StartC(Form: Text)
    var
        Row: Record "QCL VS Row";
    begin
        State.Start(Form, false);
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'A';
        Row.Insert();
        Commit();
    end;

    local procedure DoneC()
    begin
        Assert.AreEqual(Want, StrSubstNo('%1', State.GetTrace()), 'What BC did');
    end;

    [RequestPageHandler]
    procedure OkC(var R: TestRequestPage "QCL VS Main")
    begin
        R.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure CancelC(var R: TestRequestPage "QCL VS Main")
    begin
        R.Cancel().Invoke();
    end;
}
