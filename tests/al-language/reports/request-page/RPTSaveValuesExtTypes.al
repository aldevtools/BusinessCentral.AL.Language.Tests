// A report extension adds request page fields to a report with SaveValues = true. Claim: after a close with OK the next run shows the values the user set in the
// extension's fields, and the extension's OnPreReport reads them, for Integer, Decimal, Date, Option, Enum, Code, Guid and DateTime; a later OK with the type's
// default value replaces them. Boolean and Text: codeunit 84549, SaveValues_ExtensionFields_SecondRun.
// Fixtures used: the objects of RPTSaveValuesExtFixtures.al (87771 to 87773, 87782), Probe Observer (codeunit 69160).
codeunit 87778 "RPT SVX Types Tests"
{
    // local object: each test commits, and runs the reports of this topic.
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Obs: Codeunit "Probe Observer";
        Log: Codeunit "RPT SVX Types Log";
        HandlerMode: Integer;
        ShapeName: Text;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure SaveValues_ExtensionTypes_SecondRun()
    begin
        // A run that stores default values first, so the observed runs do not depend on what earlier runs stored.
        Run(3, 'reset');
        Run(1, 'set');
        Run(2, 'next');
        Run(3, 'reset to default');
        Run(2, 'after default');
        Obs.Expect('reset log', 'ext OnPreReport int=0 dec=0 date= opt=0 enum=0 code= guid={00000000-0000-0000-0000-000000000000} datetime=;');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('next shown', 'base=5 int=7 dec=12.50 date=3/17/2031 opt=Third enum=Blue code=ABC guid={11223344-5566-7788-99aa-bbccddeeff00} datetime=3/17/2031 1:45 PM');
        Obs.Expect('next log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('reset to default log', 'ext OnPreReport int=0 dec=0 date= opt=0 enum=0 code= guid={00000000-0000-0000-0000-000000000000} datetime=;');
        Obs.Expect('after default shown', 'base=0 int=0 dec=0.00 date= opt=First enum=Red code= guid={00000000-0000-0000-0000-000000000000} datetime=');
        Obs.Expect('after default log', 'ext OnPreReport int=0 dec=0 date= opt=0 enum=0 code= guid={00000000-0000-0000-0000-000000000000} datetime=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Caller_RunModal_AfterOk_AllTypes()
    var
        Rep: Report "RPT SVX Types";
    begin
        Run(1, 'set');
        Commit();
        Log.Take();
        HandlerMode := 2;
        ShapeName := 'caller';
        Rep.SetTypes(9, 3.25, DMY2Date(1, 2, 2032), 1, Enum::"RPT SVX Color"::Green, 'XYZ', '{99999999-8888-7777-6666-555544443333}', CreateDateTime(DMY2Date(1, 2, 2032), 080000T));
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Run(2, 'later');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('caller shown', 'base=5 int=9 dec=3.25 date=2/1/2032 opt=Second enum=Green code=XYZ guid={99999999-8888-7777-6666-555544443333} datetime=2/1/2032 8:00 AM');
        Obs.Expect('caller log', 'ext OnPreReport int=9 dec=3.25 date=2032-02-01 opt=1 enum=1 code=XYZ guid={99999999-8888-7777-6666-555544443333} datetime=2032-02-01T08:00:00Z;');
        Obs.Expect('later shown', 'base=5 int=9 dec=3.25 date=2/1/2032 opt=Second enum=Green code=XYZ guid={99999999-8888-7777-6666-555544443333} datetime=2/1/2032 8:00 AM');
        Obs.Expect('later log', 'ext OnPreReport int=9 dec=3.25 date=2032-02-01 opt=1 enum=1 code=XYZ guid={99999999-8888-7777-6666-555544443333} datetime=2032-02-01T08:00:00Z;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Caller_RunModal_AfterOk_TypeDefaults()
    var
        Rep: Report "RPT SVX Types";
        NullGuid: Guid;
    begin
        Run(1, 'set');
        Commit();
        Log.Take();
        HandlerMode := 2;
        ShapeName := 'caller';
        Rep.SetTypes(0, 0, 0D, 0, Enum::"RPT SVX Color"::Red, '', NullGuid, 0DT);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Run(2, 'later');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('caller shown', 'base=5 int=0 dec=0.00 date= opt=First enum=Red code= guid={00000000-0000-0000-0000-000000000000} datetime=');
        Obs.Expect('caller log', 'ext OnPreReport int=0 dec=0 date= opt=0 enum=0 code= guid={00000000-0000-0000-0000-000000000000} datetime=;');
        Obs.Expect('later shown', 'base=5 int=0 dec=0.00 date= opt=First enum=Red code= guid={00000000-0000-0000-0000-000000000000} datetime=');
        Obs.Expect('later log', 'ext OnPreReport int=0 dec=0 date= opt=0 enum=0 code= guid={00000000-0000-0000-0000-000000000000} datetime=;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Caller_RunModal_AfterOk_OneType()
    var
        Rep: Report "RPT SVX Types";
    begin
        Run(1, 'set');
        Commit();
        Log.Take();
        HandlerMode := 2;
        ShapeName := 'caller';
        Rep.SetOnlyInt(9);
        Rep.RunModal();
        Obs.Observe('caller log', Log.Take());
        Run(2, 'later');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('caller shown', 'base=5 int=9 dec=12.50 date=3/17/2031 opt=Third enum=Blue code=ABC guid={11223344-5566-7788-99aa-bbccddeeff00} datetime=3/17/2031 1:45 PM');
        Obs.Expect('caller log', 'ext OnPreReport int=9 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('later shown', 'base=5 int=9 dec=12.50 date=3/17/2031 opt=Third enum=Blue code=ABC guid={11223344-5566-7788-99aa-bbccddeeff00} datetime=3/17/2031 1:45 PM');
        Obs.Expect('later log', 'ext OnPreReport int=9 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Close_HandlerError_AllTypes()
    begin
        Run(1, 'set');
        Commit();
        Log.Take();
        HandlerMode := 4;
        ShapeName := 'shape';
        asserterror Report.RunModal(Report::"RPT SVX Types");
        Obs.ObserveError('shape error');
        Obs.Observe('shape log', Log.Take());
        Run(2, 'next');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('shape error|text', 'handler stops');
        Obs.Expect('shape error|code', 'Dialog');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=5 int=7 dec=12.50 date=3/17/2031 opt=Third enum=Blue code=ABC guid={11223344-5566-7788-99aa-bbccddeeff00} datetime=3/17/2031 1:45 PM');
        Obs.Expect('next log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Verify();
    end;

    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure Close_NoAction_AllTypes()
    begin
        Run(1, 'set');
        Commit();
        Log.Take();
        HandlerMode := 5;
        ShapeName := 'shape';
        Report.RunModal(Report::"RPT SVX Types");
        Obs.Observe('shape log', Log.Take());
        Run(2, 'next');
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('shape log', '');
        Obs.Expect('next shown', 'base=5 int=7 dec=12.50 date=3/17/2031 opt=Third enum=Blue code=ABC guid={11223344-5566-7788-99aa-bbccddeeff00} datetime=3/17/2031 1:45 PM');
        Obs.Expect('next log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Verify();
    end;

    // A run without its request page starts from the stored values, as a run with it does.
    [Test]
    [HandlerFunctions('TypesHandler')]
    procedure RunWithoutPage_AfterOk_AllTypes()
    var
        Rep: Report "RPT SVX Types";
        Saved: Report "RPT SVX Types";
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
    begin
        Run(1, 'set');
        Report.RunModal(Report::"RPT SVX Types", false);
        Obs.Observe('static log', Log.Take());
        Rep.UseRequestPage(false);
        Rep.RunModal();
        Obs.Observe('variable log', Log.Take());
        TempBlob.CreateOutStream(OutStr);
        Obs.Observe('SaveAs', Format(Saved.SaveAs('', ReportFormat::Xml, OutStr), 0, 9));
        Obs.ObserveError('SaveAs error');
        Obs.Observe('SaveAs log', Log.Take());
        Obs.Expect('set log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('static log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('variable log', 'ext OnPreReport int=7 dec=12.5 date=2031-03-17 opt=2 enum=2 code=ABC guid={11223344-5566-7788-99AA-BBCCDDEEFF00} datetime=2031-03-17T13:45:00Z;');
        Obs.Expect('SaveAs', 'false');
        Obs.Expect('SaveAs error|text', 'Report 87772 is a processing-only report. Output cannot be rendered and saved to a file.');
        Obs.Expect('SaveAs error|code', 'ReportProcessingOnly');
        Obs.Expect('SaveAs log', '');
        Obs.Verify();
    end;

    local procedure Run(NewMode: Integer; NewShapeName: Text)
    begin
        Commit();
        Log.Take();
        HandlerMode := NewMode;
        ShapeName := NewShapeName;
        Report.RunModal(Report::"RPT SVX Types");
        Obs.Observe(NewShapeName + ' log', Log.Take());
    end;

    [RequestPageHandler]
    procedure TypesHandler(var RP: TestRequestPage "RPT SVX Types")
    var
        NullGuid: Guid;
    begin
        case HandlerMode of
            1:
                begin
                    RP.BaseInt.SetValue(5);
                    RP.ExtInt.SetValue(7);
                    RP.ExtDec.SetValue(12.5);
                    RP.ExtDate.SetValue(DMY2Date(17, 3, 2031));
                    RP.ExtOpt.SetValue('Third');
                    RP.ExtEnum.SetValue('Blue');
                    RP.ExtCode.SetValue('abc');
                    RP.ExtGuid.SetValue('{11223344-5566-7788-99AA-BBCCDDEEFF00}');
                    RP.ExtDateTime.SetValue(CreateDateTime(DMY2Date(17, 3, 2031), 134530T));
                end;
            2:
                Obs.Observe(ShapeName + ' shown', 'base=' + RP.BaseInt.Value() + ' int=' + RP.ExtInt.Value() + ' dec=' + RP.ExtDec.Value() + ' date=' + RP.ExtDate.Value() +
                  ' opt=' + RP.ExtOpt.Value() + ' enum=' + RP.ExtEnum.Value() + ' code=' + RP.ExtCode.Value() + ' guid=' + RP.ExtGuid.Value() +
                  ' datetime=' + RP.ExtDateTime.Value());
            3:
                begin
                    RP.BaseInt.SetValue(0);
                    RP.ExtInt.SetValue(0);
                    RP.ExtDec.SetValue(0);
                    RP.ExtDate.SetValue(0D);
                    RP.ExtOpt.SetValue('First');
                    RP.ExtEnum.SetValue('Red');
                    RP.ExtCode.SetValue('');
                    RP.ExtGuid.SetValue(NullGuid);
                    RP.ExtDateTime.SetValue(0DT);
                end;
            4, 5:
                begin
                    RP.BaseInt.SetValue(6);
                    RP.ExtInt.SetValue(8);
                    RP.ExtDec.SetValue(1.75);
                    RP.ExtDate.SetValue(DMY2Date(2, 4, 2033));
                    RP.ExtOpt.SetValue('Second');
                    RP.ExtEnum.SetValue('Green');
                    RP.ExtCode.SetValue('new');
                    RP.ExtGuid.SetValue('{AAAAAAAA-BBBB-CCCC-DDDD-EEEEFFFF0000}');
                    RP.ExtDateTime.SetValue(CreateDateTime(DMY2Date(2, 4, 2033), 101500T));
                end;
        end;
        case HandlerMode of
            4:
                Error('handler stops');
            5:
                ;
            else
                RP.OK().Invoke();
        end;
    end;
}
