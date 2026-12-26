// Split from ProbeTypeFormsAndFilters.al (corpus restructure): the tests of this file that belong to objects/table/properties/initvalue.

codeunit 50146 "Probe Type Forms Obj"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure DateFormula_InitValue_OfTableField()
    var
        Row: Record "Probe Ty Row";
        Observer: Codeunit "Probe Observer";
    begin
        Row.Init();
        Observer.Observe('afterInit', Format(Row.Period));
        Observer.Observe('calcDateFromJan1', Format(CalcDate(Row.Period, DMY2Date(1, 1, 2030)), 0, 9));
        Observer.Expect('afterInit', '1Y');
        Observer.Expect('calcDateFromJan1', '2031-01-01');
        Observer.Verify();
    end;
}
