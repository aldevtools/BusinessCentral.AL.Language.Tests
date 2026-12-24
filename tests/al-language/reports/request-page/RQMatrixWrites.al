// Probe (al-runner issue 11500): the request page matrix, which client operation ends the blank.
// Scope: in-scope
// Fixtures used: SH Trace (codeunit 53001); own objects 94340 - 94375
// BC versions: 27, 28, 29

codeunit 94342 "LT RQM Write Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Trace: Codeunit "SH Trace";
        Mode: Text;
        Opens: Integer;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorEmptyRead()
    begin
        Trace.Reset();
        Mode := 'MirrorEmptyRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('COth=;CZ=;CG=;EZ=;EG=;EOwn=;EExpr=;query oth=p0 z=z0 g=g0;run g=g0;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorEmptyAction()
    begin
        Trace.Reset();
        Mode := 'MirrorEmptyAction';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Mirror");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('invoke ANone;query oth=p0 z=z0 g=g0;error=The action with ID = 1796003500 is not found on the page.;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteCOth()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteCOth';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set COth ok;COth=w;CZ=z0;CG=g0;EZ=z0;EG=g0;EOwn=e0;EExpr=e0!;query oth=w z=z0 g=g0;run g=g0;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteCZ()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set CZ ok;COth=p0;CZ=w;CG=g0;EZ=w;EG=g0;EOwn=e0;EExpr=e0!;query oth=p0 z=w g=g0;run g=g0;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteCG()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteCG';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set CG ok;COth=p0;CZ=z0;CG=w;EZ=z0;EG=w;EOwn=e0;EExpr=e0!;query oth=p0 z=z0 g=w;run g=w;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteEZ()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteEZ';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set EZ ok;COth=p0;CZ=w;CG=g0;EZ=w;EG=g0;EOwn=e0;EExpr=e0!;query oth=p0 z=w g=g0;run g=g0;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteEG()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteEG';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set EG ok;COth=p0;CZ=z0;CG=w;EZ=z0;EG=w;EOwn=e0;EExpr=e0!;query oth=p0 z=z0 g=w;run g=w;');
    end;

    [Test]
    [HandlerFunctions('H_Mirror')]
    procedure MirrorWriteEOwn()
    begin
        Trace.Reset();
        Mode := 'MirrorWriteEOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror");
        AssertTrace('set EOwn ok;COth=p0;CZ=z0;CG=g0;EZ=z0;EG=g0;EOwn=w;EExpr=w!;query oth=p0 z=z0 g=g0;run g=g0;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunEmptyRead()
    begin
        Trace.Reset();
        Mode := 'MirrorRunEmptyRead';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('COth=;CZ=;CG=;EZ=;EG=;EOwn=;EExpr=;query oth=p0 z=z0 g=g0;run g=g0;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunEmptyAction()
    begin
        Trace.Reset();
        Mode := 'MirrorRunEmptyAction';
        Opens := 0;
        asserterror Report.Run(Report::"LT RQM Mirror Run");
        Trace.Add('error=' + GetLastErrorText());
        AssertTrace('invoke ANone;query oth=p0 z=z0 g=g0;error=The action with ID = 791832709 is not found on the page.;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteCOth()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteCOth';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set COth ok;COth=w;CZ=z0;CG=g0;EZ=z0;EG=g0;EOwn=e0;EExpr=e0!;query oth=w z=z0 g=g0;run g=g0;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteCZ()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteCZ';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set CZ ok;COth=p0;CZ=w;CG=g0;EZ=w;EG=g0;EOwn=e0;EExpr=e0!;query oth=p0 z=w g=g0;run g=g0;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteCG()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteCG';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set CG ok;COth=p0;CZ=z0;CG=w;EZ=z0;EG=w;EOwn=e0;EExpr=e0!;query oth=p0 z=z0 g=w;run g=w;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteEZ()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteEZ';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set EZ ok;COth=p0;CZ=w;CG=g0;EZ=w;EG=g0;EOwn=e0;EExpr=e0!;query oth=p0 z=w g=g0;run g=g0;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteEG()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteEG';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set EG ok;COth=p0;CZ=z0;CG=w;EZ=z0;EG=w;EOwn=e0;EExpr=e0!;query oth=p0 z=z0 g=w;run g=w;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_MirrorRun')]
    procedure MirrorRunWriteEOwn()
    begin
        Trace.Reset();
        Mode := 'MirrorRunWriteEOwn';
        Opens := 0;
        Report.Run(Report::"LT RQM Mirror Run");
        AssertTrace('set EOwn ok;COth=p0;CZ=z0;CG=g0;EZ=z0;EG=g0;EOwn=w;EExpr=w!;query oth=p0 z=z0 g=g0;run g=g0;xpre;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetOk()
    begin
        Trace.Reset();
        Mode := 'AfterSetOk';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set COth ok;CTx=o0;COth=w;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=w i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetBoolean()
    begin
        Trace.Reset();
        Mode := 'AfterSetBoolean';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CB ok;CTx=o0;COth=p0;CI=5;CB=No;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetWrongType()
    begin
        Trace.Reset();
        Mode := 'AfterSetWrongType';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('set CI ERR Validation error for Field: CI,  Message = ''Your entry of ''abc'' is not an acceptable value for ''CI''. The value "abc" can''t be evaluated into type Integer.'';CTx=;COth=;CI=;CB=;CExpr=;CRw=;CRec=;CLk=;CG=;CRo=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetRejected()
    begin
        Trace.Reset();
        Mode := 'AfterSetRejected';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('set CI ERR Validation error for Field: CI,  Message = ''no13'';CTx=;COth=;CI=;CB=;CExpr=;CRw=;CRec=;CLk=;CG=;CRo=;query tx=o0 oth=half i=13 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetValidated()
    begin
        Trace.Reset();
        Mode := 'AfterSetValidated';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CI ok;CTx=o0;COth=p0;CI=7;CB=Yes;CExpr=8;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=7 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetSameInteger()
    begin
        Trace.Reset();
        Mode := 'AfterSetSameInteger';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CI ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetBlankText()
    begin
        Trace.Reset();
        Mode := 'AfterSetBlankText';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CTx ok;CTx=;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx= oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetSameText()
    begin
        Trace.Reset();
        Mode := 'AfterSetSameText';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CTx ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterLookup()
    begin
        Trace.Reset();
        Mode := 'AfterLookup';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;SRC;Lookup CLk ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=lk;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterLookupRefused()
    begin
        Trace.Reset();
        Mode := 'AfterLookupRefused';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;Lookup CLkF ok;CTx=o0;COth=lkf;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=lkf i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterAssistEdit()
    begin
        Trace.Reset();
        Mode := 'AfterAssistEdit';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;AssistEdit CAs ok;CTx=o0;COth=as;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=as i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterDrilldown()
    begin
        Trace.Reset();
        Mode := 'AfterDrilldown';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;Drilldown CDd ok;CTx=o0;COth=dd;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=dd i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterActionInvoke()
    begin
        Trace.Reset();
        Mode := 'AfterActionInvoke';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('invoke ANone ERR The action with ID = 919633486 is not found on the page.;CTx=;COth=;CI=;CB=;CExpr=;CRw=;CRec=;CLk=;CG=;CRo=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterRejectedInsertsRow()
    begin
        Trace.Reset();
        Mode := 'AfterRejectedInsertsRow';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('set CRejIns ERR Validation error for Field: CRejIns,  Message = ''gone'';CTx=;COth=;CI=;CB=;CExpr=;CRw=;CRec=;CLk=;CG=;CRo=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=x rows=1;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetRecordField()
    begin
        Trace.Reset();
        Mode := 'AfterSetRecordField';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('set CRec ERR The row does not exist on the TestPage.;CTx=;COth=;CI=;CB=;CExpr=;CRw=;CRec=;CLk=;CG=;CRo=;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetRecordMember()
    begin
        Trace.Reset();
        Mode := 'AfterSetRecordMember';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CRw ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=w;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=w g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetNotEditable()
    begin
        Trace.Reset();
        Mode := 'AfterSetNotEditable';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CRo ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=w;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=w rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetExpression()
    begin
        Trace.Reset();
        Mode := 'AfterSetExpression';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CExpr ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=g0;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Empty')]
    procedure AfterSetReportGlobal()
    begin
        Trace.Reset();
        Mode := 'AfterSetReportGlobal';
        Opens := 0;
        Report.Run(Report::"LT RQM Empty");
        AssertTrace('SRC;set CG ok;CTx=o0;COth=p0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;CLk=l0;CG=w;CRo=r0;query tx=o0 oth=p0 i=5 rw=rw1 g=w ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure WrittenThenEmptied()
    begin
        Trace.Reset();
        Mode := 'WrittenThenEmptied';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;SRC;set COth ok;SRC;AssistEdit CFilU ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=;COth=w;query tx=o0 oth=w i=5 rw=rw1 g=g0 ro=r0 rows=0;');
    end;

    [Test]
    [HandlerFunctions('H_Rows')]
    procedure EmptiedThenWritten()
    begin
        Trace.Reset();
        Mode := 'EmptiedThenWritten';
        Opens := 0;
        Report.Run(Report::"LT RQM Rows");
        AssertTrace('SRC;set CRejFil ERR Validation error for Field: CRejFil,  Message = ''gone'';SRC;set COth ok;CTx=o0;CI=5;CB=Yes;CExpr=6;CRw=rw1;CRec=n0;COth=w;query tx=o0 oth=w i=5 rw=rw1 g=g0 ro=r0 rows=1;');
    end;

    [RequestPageHandler]
    procedure H_Mirror(var Page: TestRequestPage "LT RQM Mirror")
    begin
        case Mode of
            'MirrorEmptyRead':
                begin
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorEmptyAction':
                begin
                    Trace.Add('invoke ANone');
                    Page.ANone.Invoke();
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteCOth':
                begin
                    if not Try8(Page) then
                        Trace.Add('set COth ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteCZ':
                begin
                    if not Try9(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteCG':
                begin
                    if not Try10(Page) then
                        Trace.Add('set CG ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteEZ':
                begin
                    if not Try11(Page) then
                        Trace.Add('set EZ ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteEG':
                begin
                    if not Try12(Page) then
                        Trace.Add('set EG ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorWriteEOwn':
                begin
                    if not Try13(Page) then
                        Trace.Add('set EOwn ERR ' + GetLastErrorText());
                    if not Try1(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try2(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try3(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try4(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try5(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try6(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try7(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_MirrorRun(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        case Mode of
            'MirrorRunEmptyRead':
                begin
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunEmptyAction':
                begin
                    Trace.Add('invoke ANone');
                    Page.ANone.Invoke();
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteCOth':
                begin
                    if not Try21(Page) then
                        Trace.Add('set COth ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteCZ':
                begin
                    if not Try22(Page) then
                        Trace.Add('set CZ ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteCG':
                begin
                    if not Try23(Page) then
                        Trace.Add('set CG ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteEZ':
                begin
                    if not Try24(Page) then
                        Trace.Add('set EZ ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteEG':
                begin
                    if not Try25(Page) then
                        Trace.Add('set EG ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'MirrorRunWriteEOwn':
                begin
                    if not Try26(Page) then
                        Trace.Add('set EOwn ERR ' + GetLastErrorText());
                    if not Try14(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try15(Page) then
                        Trace.Add('CZ ERR ' + GetLastErrorText());
                    if not Try16(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try17(Page) then
                        Trace.Add('EZ ERR ' + GetLastErrorText());
                    if not Try18(Page) then
                        Trace.Add('EG ERR ' + GetLastErrorText());
                    if not Try19(Page) then
                        Trace.Add('EOwn ERR ' + GetLastErrorText());
                    if not Try20(Page) then
                        Trace.Add('EExpr ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Empty(var Page: TestRequestPage "LT RQM Empty")
    begin
        case Mode of
            'AfterSetOk':
                begin
                    if not Try27(Page) then
                        Trace.Add('set COth ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetBoolean':
                begin
                    if not Try38(Page) then
                        Trace.Add('set CB ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetWrongType':
                begin
                    if not Try39(Page) then
                        Trace.Add('set CI ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetRejected':
                begin
                    if not Try40(Page) then
                        Trace.Add('set CI ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetValidated':
                begin
                    if not Try41(Page) then
                        Trace.Add('set CI ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetSameInteger':
                begin
                    if not Try42(Page) then
                        Trace.Add('set CI ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetBlankText':
                begin
                    if not Try43(Page) then
                        Trace.Add('set CTx ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetSameText':
                begin
                    if not Try44(Page) then
                        Trace.Add('set CTx ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterLookup':
                begin
                    if not Try45(Page) then
                        Trace.Add('Lookup CLk ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterLookupRefused':
                begin
                    if not Try46(Page) then
                        Trace.Add('Lookup CLkF ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterAssistEdit':
                begin
                    if not Try47(Page) then
                        Trace.Add('AssistEdit CAs ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterDrilldown':
                begin
                    if not Try48(Page) then
                        Trace.Add('Drilldown CDd ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterActionInvoke':
                begin
                    if not Try49(Page) then
                        Trace.Add('invoke ANone ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterRejectedInsertsRow':
                begin
                    if not Try50(Page) then
                        Trace.Add('set CRejIns ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetRecordField':
                begin
                    if not Try51(Page) then
                        Trace.Add('set CRec ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetRecordMember':
                begin
                    if not Try52(Page) then
                        Trace.Add('set CRw ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetNotEditable':
                begin
                    if not Try53(Page) then
                        Trace.Add('set CRo ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetExpression':
                begin
                    if not Try54(Page) then
                        Trace.Add('set CExpr ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'AfterSetReportGlobal':
                begin
                    if not Try55(Page) then
                        Trace.Add('set CG ERR ' + GetLastErrorText());
                    if not Try28(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try29(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    if not Try30(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try31(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try32(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try33(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try34(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try35(Page) then
                        Trace.Add('CLk ERR ' + GetLastErrorText());
                    if not Try36(Page) then
                        Trace.Add('CG ERR ' + GetLastErrorText());
                    if not Try37(Page) then
                        Trace.Add('CRo ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [RequestPageHandler]
    procedure H_Rows(var Page: TestRequestPage "LT RQM Rows")
    begin
        case Mode of
            'WrittenThenEmptied':
                begin
                    if not Try56(Page) then
                        Trace.Add('set COth ERR ' + GetLastErrorText());
                    if not Try57(Page) then
                        Trace.Add('AssistEdit CFilU ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try59(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try60(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
            'EmptiedThenWritten':
                begin
                    if not Try65(Page) then
                        Trace.Add('set CRejFil ERR ' + GetLastErrorText());
                    if not Try56(Page) then
                        Trace.Add('set COth ERR ' + GetLastErrorText());
                    if not Try58(Page) then
                        Trace.Add('CTx ERR ' + GetLastErrorText());
                    if not Try59(Page) then
                        Trace.Add('CI ERR ' + GetLastErrorText());
                    if not Try60(Page) then
                        Trace.Add('CB ERR ' + GetLastErrorText());
                    if not Try61(Page) then
                        Trace.Add('CExpr ERR ' + GetLastErrorText());
                    if not Try62(Page) then
                        Trace.Add('CRw ERR ' + GetLastErrorText());
                    if not Try63(Page) then
                        Trace.Add('CRec ERR ' + GetLastErrorText());
                    if not Try64(Page) then
                        Trace.Add('COth ERR ' + GetLastErrorText());
                    Page.OK().Invoke();
                end;
        end;
    end;

    [TryFunction]
    local procedure Try1(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try2(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try3(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('CG=' + Format(Page.CG.Value()));
    end;

    [TryFunction]
    local procedure Try4(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('EZ=' + Format(Page.EZ.Value()));
    end;

    [TryFunction]
    local procedure Try5(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('EG=' + Format(Page.EG.Value()));
    end;

    [TryFunction]
    local procedure Try6(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('EOwn=' + Format(Page.EOwn.Value()));
    end;

    [TryFunction]
    local procedure Try7(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Trace.Add('EExpr=' + Format(Page.EExpr.Value()));
    end;

    [TryFunction]
    local procedure Try8(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try9(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.CZ.SetValue('w');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try10(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.CG.SetValue('w');
        Trace.Add('set CG ok');
    end;

    [TryFunction]
    local procedure Try11(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.EZ.SetValue('w');
        Trace.Add('set EZ ok');
    end;

    [TryFunction]
    local procedure Try12(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.EG.SetValue('w');
        Trace.Add('set EG ok');
    end;

    [TryFunction]
    local procedure Try13(var Page: TestRequestPage "LT RQM Mirror")
    begin
        Page.EOwn.SetValue('w');
        Trace.Add('set EOwn ok');
    end;

    [TryFunction]
    local procedure Try14(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try15(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('CZ=' + Format(Page.CZ.Value()));
    end;

    [TryFunction]
    local procedure Try16(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('CG=' + Format(Page.CG.Value()));
    end;

    [TryFunction]
    local procedure Try17(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('EZ=' + Format(Page.EZ.Value()));
    end;

    [TryFunction]
    local procedure Try18(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('EG=' + Format(Page.EG.Value()));
    end;

    [TryFunction]
    local procedure Try19(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('EOwn=' + Format(Page.EOwn.Value()));
    end;

    [TryFunction]
    local procedure Try20(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Trace.Add('EExpr=' + Format(Page.EExpr.Value()));
    end;

    [TryFunction]
    local procedure Try21(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try22(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.CZ.SetValue('w');
        Trace.Add('set CZ ok');
    end;

    [TryFunction]
    local procedure Try23(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.CG.SetValue('w');
        Trace.Add('set CG ok');
    end;

    [TryFunction]
    local procedure Try24(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.EZ.SetValue('w');
        Trace.Add('set EZ ok');
    end;

    [TryFunction]
    local procedure Try25(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.EG.SetValue('w');
        Trace.Add('set EG ok');
    end;

    [TryFunction]
    local procedure Try26(var Page: TestRequestPage "LT RQM Mirror Run")
    begin
        Page.EOwn.SetValue('w');
        Trace.Add('set EOwn ok');
    end;

    [TryFunction]
    local procedure Try27(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try28(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try29(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try30(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try31(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CB=' + Format(Page.CB.Value()));
    end;

    [TryFunction]
    local procedure Try32(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try33(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CRw=' + Format(Page.CRw.Value()));
    end;

    [TryFunction]
    local procedure Try34(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CRec=' + Format(Page.CRec.Value()));
    end;

    [TryFunction]
    local procedure Try35(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CLk=' + Format(Page.CLk.Value()));
    end;

    [TryFunction]
    local procedure Try36(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CG=' + Format(Page.CG.Value()));
    end;

    [TryFunction]
    local procedure Try37(var Page: TestRequestPage "LT RQM Empty")
    begin
        Trace.Add('CRo=' + Format(Page.CRo.Value()));
    end;

    [TryFunction]
    local procedure Try38(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CB.SetValue(false);
        Trace.Add('set CB ok');
    end;

    [TryFunction]
    local procedure Try39(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CI.SetValue('abc');
        Trace.Add('set CI ok');
    end;

    [TryFunction]
    local procedure Try40(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CI.SetValue(13);
        Trace.Add('set CI ok');
    end;

    [TryFunction]
    local procedure Try41(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CI.SetValue(7);
        Trace.Add('set CI ok');
    end;

    [TryFunction]
    local procedure Try42(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CI.SetValue(5);
        Trace.Add('set CI ok');
    end;

    [TryFunction]
    local procedure Try43(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CTx.SetValue('');
        Trace.Add('set CTx ok');
    end;

    [TryFunction]
    local procedure Try44(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CTx.SetValue('o0');
        Trace.Add('set CTx ok');
    end;

    [TryFunction]
    local procedure Try45(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CLk.Lookup();
        Trace.Add('Lookup CLk ok');
    end;

    [TryFunction]
    local procedure Try46(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CLkF.Lookup();
        Trace.Add('Lookup CLkF ok');
    end;

    [TryFunction]
    local procedure Try47(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CAs.AssistEdit();
        Trace.Add('AssistEdit CAs ok');
    end;

    [TryFunction]
    local procedure Try48(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CDd.Drilldown();
        Trace.Add('Drilldown CDd ok');
    end;

    [TryFunction]
    local procedure Try49(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.ANone.Invoke();
        Trace.Add('invoke ANone ok');
    end;

    [TryFunction]
    local procedure Try50(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CRejIns.SetValue('x');
        Trace.Add('set CRejIns ok');
    end;

    [TryFunction]
    local procedure Try51(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CRec.SetValue('w');
        Trace.Add('set CRec ok');
    end;

    [TryFunction]
    local procedure Try52(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CRw.SetValue('w');
        Trace.Add('set CRw ok');
    end;

    [TryFunction]
    local procedure Try53(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CRo.SetValue('w');
        Trace.Add('set CRo ok');
    end;

    [TryFunction]
    local procedure Try54(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CExpr.SetValue(9);
        Trace.Add('set CExpr ok');
    end;

    [TryFunction]
    local procedure Try55(var Page: TestRequestPage "LT RQM Empty")
    begin
        Page.CG.SetValue('w');
        Trace.Add('set CG ok');
    end;

    [TryFunction]
    local procedure Try56(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.COth.SetValue('w');
        Trace.Add('set COth ok');
    end;

    [TryFunction]
    local procedure Try57(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CFilU.AssistEdit();
        Trace.Add('AssistEdit CFilU ok');
    end;

    [TryFunction]
    local procedure Try58(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CTx=' + Format(Page.CTx.Value()));
    end;

    [TryFunction]
    local procedure Try59(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CI=' + Format(Page.CI.Value()));
    end;

    [TryFunction]
    local procedure Try60(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CB=' + Format(Page.CB.Value()));
    end;

    [TryFunction]
    local procedure Try61(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CExpr=' + Format(Page.CExpr.Value()));
    end;

    [TryFunction]
    local procedure Try62(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CRw=' + Format(Page.CRw.Value()));
    end;

    [TryFunction]
    local procedure Try63(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('CRec=' + Format(Page.CRec.Value()));
    end;

    [TryFunction]
    local procedure Try64(var Page: TestRequestPage "LT RQM Rows")
    begin
        Trace.Add('COth=' + Format(Page.COth.Value()));
    end;

    [TryFunction]
    local procedure Try65(var Page: TestRequestPage "LT RQM Rows")
    begin
        Page.CRejFil.SetValue('x');
        Trace.Add('set CRejFil ok');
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
