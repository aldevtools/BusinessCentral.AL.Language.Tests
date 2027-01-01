// Which view a report data item starts with. A view (filter, key, direction, marks, filter group) is set on the item by a
// trigger, by a procedure of the report, or by the caller, at different places; each test compares the log of what every
// data item saw and the returned parameters text. The report extension adds data items and triggers. BC 28.5 measured.
// Not measured: a report that shows a request page with fields from a variable the caller filtered.
codeunit 99722 "QCL Item View Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "QCL VI State";
        Want: Text;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_None()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('none');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_Pre()
    begin
        Want := 'pre;A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_APre()
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('a-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_ARow()
    begin
        Want := 'A-;a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('a-row');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_APost()
    begin
        Want := 'A-;a-post;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('a-post');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_BPre()
    begin
        Want := 'A-;B-;b-pre;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('b-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_BRow()
    begin
        Want := 'A-;B-;b1;b-row;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('b-row');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_BPost()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;b-post;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BNKF;BNNKF;BTKF;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BT">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('b-post');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_BNPre()
    begin
        Want := 'A-;B-;b1;BN-;bn-pre;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('bn-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_BNPost()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;bn-post;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('bn-post');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_CPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;c-pre;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BNKF;BNNKF;BTKF;CKF;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BT">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="C">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('c-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_ExtPre()
    begin
        Want := 'ext-pre;A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('ext-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_ExtAPre()
    begin
        Want := 'A-;ext-a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('ext-a-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_ExtARow()
    begin
        Want := 'A-;ext-a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('ext-a-row');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_XBPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;xb-pre;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('xb-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure Leave_XPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;x-pre;XN-;XN-;X-;XN-;XN-;D-;post;A-;BKF;BNKF;BNNKF;BTKF;CKF;D-;XBKF;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="BT">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="C">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Leave('x-pre');
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure LeaveVar_APre()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field2) WHERE(Field2=1(&lt;&gt;Z))</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Begins('a-pre', false);
        Done(Rep.RunRequestPage());
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure LeaveVar_Caller()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        Begins('none', false);
        Rep.ChangeAll();
        Done(Rep.RunRequestPage());
    end;

    [Test]
    procedure Plain_None()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('none');
    end;

    [Test]
    procedure Plain_Pre()
    begin
        Want := 'pre;A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('pre');
    end;

    [Test]
    procedure Plain_APre()
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('a-pre');
    end;

    [Test]
    procedure Plain_ARow()
    begin
        Want := 'A-;a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('a-row');
    end;

    [Test]
    procedure Plain_APost()
    begin
        Want := 'A-;a-post;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('a-post');
    end;

    [Test]
    procedure Plain_BPre()
    begin
        Want := 'A-;B-;b-pre;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('b-pre');
    end;

    [Test]
    procedure Plain_BRow()
    begin
        Want := 'A-;B-;b1;b-row;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('b-row');
    end;

    [Test]
    procedure Plain_BPost()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;b-post;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BNKF;BNNKF;BTKF;C-;D-;XB-;X-;XN-;|';
        Plain('b-post');
    end;

    [Test]
    procedure Plain_BNPre()
    begin
        Want := 'A-;B-;b1;BN-;bn-pre;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('bn-pre');
    end;

    [Test]
    procedure Plain_BNPost()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;bn-post;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('bn-post');
    end;

    [Test]
    procedure Plain_CPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;c-pre;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BNKF;BNNKF;BTKF;CKF;D-;XB-;X-;XN-;|';
        Plain('c-pre');
    end;

    [Test]
    procedure Plain_ExtPre()
    begin
        Want := 'ext-pre;A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('ext-pre');
    end;

    [Test]
    procedure Plain_ExtAPre()
    begin
        Want := 'A-;ext-a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('ext-a-pre');
    end;

    [Test]
    procedure Plain_ExtARow()
    begin
        Want := 'A-;ext-a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('ext-a-row');
    end;

    [Test]
    procedure Plain_XBPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;xb-pre;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Plain('xb-pre');
    end;

    [Test]
    procedure Plain_XPre()
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;x-pre;XN-;XN-;X-;XN-;XN-;D-;post;A-;BKF;BNKF;BNNKF;BTKF;CKF;D-;XBKF;X-;XN-;|';
        Plain('x-pre');
    end;

    [Test]
    procedure Plain_Caller()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Begins('none', true);
        Rep.ChangeAll();
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Done('');
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Ok_APre()
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Modal('a-pre', true);
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Ok_ARow()
    begin
        Want := 'A-;a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Modal('a-row', true);
    end;

    [Test]
    [HandlerFunctions('OkHandler')]
    procedure Ok_BNPre()
    begin
        Want := 'A-;B-;b1;BN-;bn-pre;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;BKF;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Modal('bn-pre', true);
    end;

    [Test]
    [HandlerFunctions('LeaveHandler')]
    procedure ModalLeave_APre()
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Modal('a-pre', false);
    end;

    [Test]
    procedure Execute_APre()
    begin
        Want := 'A-;a-pre;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Begins('a-pre', true);
        Report.Execute(Report::"QCL VI Items", '');
        Done('');
    end;

    [Test]
    procedure Execute_ARow()
    begin
        Want := 'A-;a-row;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;X-;XN-;XN-;D-;post;AKF;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        Begins('a-row', true);
        Report.Execute(Report::"QCL VI Items", '');
        Done('');
    end;

    local procedure Leave(Place: Text)
    begin
        Begins(Place, false);
        Done(Report.RunRequestPage(Report::"QCL VI Items"));
    end;

    local procedure Plain(Place: Text)
    begin
        Begins(Place, true);
        Report.Run(Report::"QCL VI Items", false);
        Done('');
    end;

    local procedure Modal(Place: Text; Close: Boolean)
    begin
        Begins(Place, Close);
        Report.RunModal(Report::"QCL VI Items");
        Done('');
    end;

    local procedure Begins(Place: Text; Close: Boolean)
    var
        Row: Record "QCL VI Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'A';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'B';
        Row.Insert();
        Commit();
        State.Start(Place, Close);
    end;

    local procedure Done(Parameters: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.GetTrace(), Parameters), 'What BC did');
    end;

    [RequestPageHandler]
    procedure LeaveHandler(var Page: TestRequestPage "QCL VI Items")
    begin
    end;

    [RequestPageHandler]
    procedure OkHandler(var Page: TestRequestPage "QCL VI Items")
    begin
        Page.OK().Invoke();
    end;

    [Test]
    procedure A_Range()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'range');
    end;

    [Test]
    procedure A_Integer()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'integer');
    end;

    [Test]
    procedure A_Reset()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'reset');
    end;

    [Test]
    procedure A_Clear()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'clear');
    end;

    [Test]
    procedure A_Mark()
    begin
        Want := '!;C Id true g0  h[] mfalse v2B;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v2B;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'mark');
    end;

    [Test]
    procedure A_Group()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'group');
    end;

    [Test]
    procedure A_Descending()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'descending');
    end;

    [Test]
    procedure A_View()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'view');
    end;

    [Test]
    procedure A_Values()
    begin
        Want := '!;C Id true g0  h[] mfalse v2V;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v2V;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'values');
    end;

    [Test]
    procedure A_Rows()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v2;t1;t2;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('a-pre', 'rows');
    end;

    [Test]
    procedure P_Range()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'range');
    end;

    [Test]
    procedure P_Integer()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'integer');
    end;

    [Test]
    procedure P_Mark()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v2B;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'mark');
    end;

    [Test]
    procedure P_Group()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'group');
    end;

    [Test]
    procedure P_Clear()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'clear');
    end;

    [Test]
    procedure P_Values()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v2V;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('p-row', 'values');
    end;

    [Test]
    procedure Q_Range()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;!;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v0;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('q-pre', 'range');
    end;

    [Test]
    procedure Q_Mark()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;!;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v2B;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('q-pre', 'mark');
    end;

    [Test]
    procedure Q_Group()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;!;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v0;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        PlainF('q-pre', 'group');
    end;

    [Test]
    procedure Table_Range()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        ViewedF('a-pre', 'range');
    end;

    [Test]
    procedure Table_Reset()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        ViewedF('a-pre', 'reset');
    end;

    [Test]
    procedure Table_RangeRow()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        ViewedF('p-row', 'range');
    end;

    [Test]
    procedure SaveAs_Range()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('a-pre', 'range', '');
    end;

    [Test]
    procedure SaveAs_Reset()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('a-pre', 'reset', '');
    end;

    [Test]
    procedure SaveAs_Integer()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('a-pre', 'integer', '');
    end;

    [Test]
    procedure SaveAs_RangeRow()
    begin
        Want := 'C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;!;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('p-row', 'range', '');
    end;

    [Test]
    procedure SaveAs_Caller()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('none', '', 'range');
    end;

    [Test]
    procedure SaveAs_CallerKey()
    begin
        Want := '!;C Id true g0  h[] mfalse v0;c1;c2;c3;D Id true g0  h[] mfalse v0;d2;d3;T Id true g0  h[] mfalse v0;N ;n1;p1;Q Id true g0  h[Id: 1] mfalse v0;q1;R ;r7;p2;Q Id true g0  h[Id: 2] mfalse v1C;q2;R ;r7;p3;Q Id true g0  h[Id: 3] mfalse v2B;q3;R ;r7;|';
        SaveF('none', '', 'key');
    end;

    [Test]
    procedure Caller_Execute()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;b3;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;XN-;X-;XN-;XN-;XN-;X-;XN-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        BeginsF('none', true);
        Rep.ChangeAll();
        Rep.Execute('');
        DoneF('');
    end;

    [Test]
    [HandlerFunctions('OkHandlerF')]
    procedure Caller_ParametersOk()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := '|<?xml version="1.0" standalone="yes"?><ReportParameters name="QCL VI Items" id="99711"><Options><Field name="Choice" /></Options><DataItems><DataItem name="A">VERSION(1) SORTING(Field1)</DataItem><DataItem name="B">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BNN">VERSION(1) SORTING(Field1)</DataItem><DataItem name="BT">VERSION(1) SORTING(Field1)</DataItem><DataItem name="C">VERSION(1) SORTING(Field1)</DataItem><DataItem name="D">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XB">VERSION(1) SORTING(Field1)</DataItem><DataItem name="X">VERSION(1) SORTING(Field1)</DataItem><DataItem name="XN">VERSION(1) SORTING(Field1)</DataItem></DataItems></ReportParameters>';
        BeginsF('none', true);
        Rep.ChangeAll();
        DoneF(Rep.RunRequestPage());
    end;

    [Test]
    [HandlerFunctions('OkHandlerF')]
    procedure Caller_ModalOk()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := 'A-;B-;b1;BN-;BNN-;BT-;XB-;b2;BN-;BNN-;BT-;XB-;b3;BN-;BNN-;BT-;XB-;C-;X-;XN-;XN-;XN-;X-;XN-;XN-;XN-;X-;XN-;XN-;XN-;D-;post;A-;B-;BN-;BNN-;BT-;C-;D-;XB-;X-;XN-;|';
        BeginsF('none', true);
        Rep.ChangeAll();
        Rep.RunModal();
        DoneF('');
    end;

    [Test]
    [HandlerFunctions('LeaveHandlerF')]
    procedure Caller_ParametersTwice()
    var
        Rep: Report "QCL VI Items";
        First: Text;
    begin
        Want := '';
        asserterror
        begin
            BeginsF('c-pre', false);
            First := Rep.RunRequestPage();
            State.Start('none', false);
            DoneF(Rep.RunRequestPage());
        end;
        Assert.ExpectedError('The object has been run. Use the function CLEAR(Report).');
    end;

    [Test]
    procedure Caller_RunTwice()
    var
        Rep: Report "QCL VI Items";
    begin
        Want := '';
        asserterror
        begin
            BeginsF('c-pre', true);
            Rep.UseRequestPage(false);
            Rep.RunModal();
            State.Start('none', true);
            Rep.RunModal();
            DoneF('');
        end;
        Assert.ExpectedError('The object has been run. Use the function CLEAR(Report).');
    end;

    local procedure PlainF(Place: Text; Form: Text)
    var
        Rep: Report "QCL VI Forms";
        Out: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        BeginsF(Place, true);
        Rep.Form(Form);
        Blob.CreateOutStream(Out);
        Rep.UseRequestPage(false);
        Rep.SaveAs('', ReportFormat::Xml, Out);
        DoneF('');
    end;

    local procedure ViewedF(Place: Text; Form: Text)
    var
        Rep: Report "QCL VI Forms";
        Row: Record "QCL VI Row";
        Out: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        BeginsF(Place, true);
        Rep.Form(Form);
        Row.SetCurrentKey(Name);
        Row.SetRange(Id, 1, 2);
        Rep.SetTableView(Row);
        Blob.CreateOutStream(Out);
        Rep.SaveAs('', ReportFormat::Xml, Out);
        DoneF('');
    end;

    local procedure SaveF(Place: Text; Form: Text; Before: Text)
    var
        Rep: Report "QCL VI Forms";
        Out: OutStream;
        Blob: Codeunit "Temp Blob";
    begin
        BeginsF(Place, true);
        if Before <> '' then
            Rep.ChangeNow(Before);
        Rep.Form(Form);
        Blob.CreateOutStream(Out);
        Rep.SaveAs('', ReportFormat::Xml, Out);
        DoneF('');
    end;

    local procedure BeginsF(Place: Text; Close: Boolean)
    var
        Row: Record "QCL VI Row";
    begin
        Row.DeleteAll();
        Row.Id := 1;
        Row.Name := 'C';
        Row.Insert();
        Row.Id := 2;
        Row.Name := 'B';
        Row.Insert();
        Row.Id := 3;
        Row.Name := 'A';
        Row.Insert();
        Commit();
        State.Start(Place, Close);
    end;

    local procedure DoneF(Parameters: Text)
    begin
        Assert.AreEqual(Want, StrSubstNo('%1|%2', State.GetTrace(), Parameters), 'What BC did');
    end;

    [RequestPageHandler]
    procedure FilterHandlerF(var Page: TestRequestPage "QCL VI Forms")
    begin
        Page.C.SetFilter(Id, '1..2');
    end;

    [RequestPageHandler]
    procedure LeaveHandlerF(var Page: TestRequestPage "QCL VI Items")
    begin
    end;

    [RequestPageHandler]
    procedure OkHandlerF(var Page: TestRequestPage "QCL VI Items")
    begin
        Page.OK().Invoke();
    end;
}
