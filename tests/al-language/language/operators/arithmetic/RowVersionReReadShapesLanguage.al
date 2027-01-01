// Split from RowVersionReReadShapes.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50129 "RVR ReRead Shapes Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure ReRead_NoSend_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVR Steps";
    begin
        Steps.Run(Observer, 'none', 'findminus');
        Observer.Expect('before/0', 'greater');
        Observer.Expect('read/0', 'greater');
        Observer.Expect('read/before', 'same');
        Observer.Verify();
    end;
}
