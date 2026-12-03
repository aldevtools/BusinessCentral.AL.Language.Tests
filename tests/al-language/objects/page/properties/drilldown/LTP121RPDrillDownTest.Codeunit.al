// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-properties
// Scope: in-scope
// Fixtures used: 00-fixtures.al (own tables, Log and Helper codeunits)
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

report 72126 "LT P121 RP DrillDown"
{
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(Row; "LT P121 Row")
        {
        }
    }

    requestpage
    {

        layout
        {
            area(Content)
            {
                field(Fld; FldVar)
                {
                    ApplicationArea = All;
                    DrillDown = true;
                }
            }
        }
    }

    var
        FldVar: Integer;
}

codeunit 72127 "LT P121 RP DrillDown Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    [HandlerFunctions('RequestHandler')]
    procedure P121_RequestPage()
    var
        Helper: Codeunit "LT P121 Helper";
    begin
        Helper.Seed();
        Commit();
        Report.Run(Report::"LT P121 RP DrillDown");
        Observer.Expect('caption', 'Fld');
        Observer.Expect('value', '7');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure RequestHandler(var RP: TestRequestPage "LT P121 RP DrillDown")
    begin
        Observer.Observe('caption', RP.Fld.Caption());
        RP.Fld.SetValue(7);
        Observer.Observe('value', RP.Fld.Value());
        RP.OK().Invoke();
    end;

    local procedure Seed()
    var
        Src: Record "LT U Page Src";
    begin
        Src.DeleteAll();
        Src.Init();
        Src.Id := 1;
        Src.Txt := 'first';
        Src.Dec := 1234.5;
        Src.Note := 'note';
        Src.Rel := 1;
        Src.AutoPlain := 1234.5;
        Src.AutoCustom := 1234.5;
        Src.AutoCurrency := 1234.5;
        Src.Insert();
    end;

    [Test]
    procedure PageExt_DrillDownOnAndOff()
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT U Base Card";
    begin
        Seed();
        Card.OpenEdit();
        asserterror Card.DrillOn.Drilldown();
        Observer.ObserveError('base_on');
        asserterror Card.DrillOff.Drilldown();
        Observer.ObserveError('base_off');
        asserterror Card.ExtDrillOn.Drilldown();
        Observer.ObserveError('ext_on');
        asserterror Card.ExtDrillOff.Drilldown();
        Observer.ObserveError('ext_off');
        Card.Close();
        Observer.Expect('base_on|text', 'drilled on');
        Observer.Expect('base_on|code', 'TestWrapped:Dialog');
        Observer.Expect('base_off|text', 'The NavDrilldownAction method is not supported.');
        Observer.Expect('base_off|code', 'MethodNotSupported');
        Observer.Expect('ext_on|text', 'ext drilled on');
        Observer.Expect('ext_on|code', 'TestWrapped:Dialog');
        Observer.Expect('ext_off|text', 'The NavDrilldownAction method is not supported.');
        Observer.Expect('ext_off|code', 'MethodNotSupported');
        Observer.Verify();
    end;
}
