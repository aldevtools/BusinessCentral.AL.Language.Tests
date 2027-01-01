// The same start views when the report is started with a parameters text that names one data item: the item the parameters
// name and the items they do not name, with and without OnInitReport. BC 28.5 measured.
codeunit 99779 "QCL Start Param Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL SP State";
        Want: Text;

    local procedure Rows()
    var
        Row: Record "QCL SP Row";
        I: Integer;
    begin
        Row.DeleteAll();
        for I := 1 to 4 do begin
            Row."Entry No." := I;
            Row.Grp := 1 + (I mod 2);
            Row.Insert();
        end;
        Commit();
    end;

    // Item: the only data item the parameters name.
    local procedure Parameters(Report: Text; Id: Integer; Item: Text): Text
    begin
        exit(StrSubstNo('<?xml version="1.0" standalone="yes"?><ReportParameters name="%1" id="%2"><DataItems><DataItem name="%3">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>', Report, Id, Item));
    end;

    // Form: how the report starts. Init: what OnInitReport sets. Before, After: what a procedure sets around a SetTableView.
    local procedure StartReport(Form: Text; Item: Text; Init: Text; Before: Text; Views: Boolean; After: Text)
    var
        Row: Record "QCL SP Row";
        Rep: Report "QCL SP Items";
        Answer: Text;
    begin
        if Init = '' then
        begin
            StartBare(Form, Item, Before, Views, After);
            exit;
        end;
        Rows();
        State.Start(Init, Form = 'leave');
        if Before <> '' then
            Rep.Change(Before);
        Row.SetRange(Grp, 2);
        if Views then
            Rep.SetTableView(Row);
        if After <> '' then
            Rep.Change(After);
        case Form of
            'execute':
                Rep.Execute(Parameters('QCL SP Items', 99765, Item));
            'ok', 'leave':
                Answer := Rep.RunRequestPage(Parameters('QCL SP Items', 99765, Item));
        end;
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.Shown(), Answer), 'What BC did');
    end;

    // The same with a report that has no OnInitReport.
    local procedure StartBare(Form: Text; Item: Text; Before: Text; Views: Boolean; After: Text)
    var
        Row: Record "QCL SP Row";
        Rep: Report "QCL SP Bare";
        Answer: Text;
    begin
        Rows();
        State.Start('', Form = 'leave');
        if Before <> '' then
            Rep.Change(Before);
        Row.SetRange(Grp, 2);
        if Views then
            Rep.SetTableView(Row);
        if After <> '' then
            Rep.Change(After);
        case Form of
            'execute':
                Rep.Execute(Parameters('QCL SP Bare', 99767, Item));
            'ok', 'leave':
                Answer := Rep.RunRequestPage(Parameters('QCL SP Bare', 99767, Item));
        end;
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.Shown(), Answer), 'What BC did');
    end;

    local procedure Save(Item: Text; Init: Text; Before: Text)
    var
        Rep: Report "QCL SP Save";
        Blob: Codeunit "Temp Blob";
        Out: OutStream;
    begin
        Rows();
        State.Start(Init, false);
        if Before <> '' then
            Rep.Change(Before);
        Blob.CreateOutStream(Out);
        Rep.SaveAs(Parameters('QCL SP Save', 99766, Item), ReportFormat::Xml, Out);
        Assert.AreEqual(Want, StrSubstNo('%1|', State.Shown()), 'What BC did');
    end;

    [RequestPageHandler]
    procedure OkHandler(var Request: TestRequestPage "QCL SP Items")
    begin
        State.Log('page');
        Request.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure BareHandler(var Request: TestRequestPage "QCL SP Bare")
    begin
        State.Log('page');
        Request.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Named_None_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'A', '', '', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Named_Range_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'A', '', 'range', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Named_Key_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'A', '', 'key', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Named_Init_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Items" id="99765"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'A', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_None_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', '', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_Range_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));2;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', 'range', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_Key_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2);2;4;1;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', 'key', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Other_Init_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));2;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Items" id="99765"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Other_InitKey_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field2);2;4;1;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Items" id="99765"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', 'key', '', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_View_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', '', true, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_ViewRange_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3));2;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', '', true, 'range');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_ViewReset_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'B', '', '', true, 'reset');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Named_ViewRange_Leave()
    begin
        Want := 'page;A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('leave', 'A', '', '', true, 'range');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Named_Range_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'A', '', 'range', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_Range_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'B', '', 'range', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_Key_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field2)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'B', '', 'key', false, '');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Other_Init_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Items" id="99765"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'B', 'range', '', false, '');
    end;

    [Test]
    [HandlerFunctions('BareHandler')]
    procedure Other_ViewRange_Ok()
    begin
        Want := 'page;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL SP Bare" id="99767"><Options><Field name="Note" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1) WHERE(Field1=1(2..3))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1) WHERE(Field2=1(1))</DataItem></DataItems></ReportParameters>';
        StartReport('ok', 'B', '', '', true, 'range');
    end;

    [Test]
    procedure Named_Range_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|';
        StartReport('execute', 'A', '', 'range', false, '');
    end;

    [Test]
    procedure Other_Range_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        StartReport('execute', 'B', '', 'range', false, '');
    end;

    [Test]
    procedure Other_Key_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        StartReport('execute', 'B', '', 'key', false, '');
    end;

    [Test]
    procedure Other_Init_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        StartReport('execute', 'B', 'range', '', false, '');
    end;

    [Test]
    procedure Other_ViewRange_Execute()
    begin
        Want := 'A VERSION(1) SORTING(Field1) WHERE(Field2=1(2));1;3;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        StartReport('execute', 'B', '', '', true, 'range');
    end;

    [Test]
    procedure Named_Range_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1) WHERE(Field2=1(1));2;4;B VERSION(1) SORTING(Field1);|';
        Save('A', '', 'range');
    end;

    [Test]
    procedure Other_Range_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        Save('B', '', 'range');
    end;

    [Test]
    procedure Other_Key_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        Save('B', '', 'key');
    end;

    [Test]
    procedure Other_Init_Save()
    begin
        Want := 'A VERSION(1) SORTING(Field1);1;2;3;4;B VERSION(1) SORTING(Field1) WHERE(Field2=1(1));|';
        Save('B', 'range', '');
    end;
}
