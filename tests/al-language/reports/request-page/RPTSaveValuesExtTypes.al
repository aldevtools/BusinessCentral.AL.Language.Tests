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
        end;
        RP.OK().Invoke();
    end;
}
