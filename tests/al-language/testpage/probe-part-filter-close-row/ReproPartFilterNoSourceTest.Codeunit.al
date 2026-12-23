// The test filters a part of a page without a source table after the part updated itself.
namespace Repro.PartFilterNoSource;

codeunit 69155 "Repro Part Filter NoSrc Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure FilterOnThePartAfterTheActionThatUpdatedIt()
    var
        Host: TestPage "Repro NoSrc Host";
    begin
        Host.OpenEdit();
        Host.Build.Invoke();
        Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        if not Host.Lines.First() then
            Error('No row for SADDLE');
        if Host.Lines."Component No.".Value() <> 'SADDLE' then
            Error('First() found %1', Host.Lines."Component No.".Value());
        Host.Close();
    end;

    [Test]
    procedure FilterOnThePartTwiceAroundASecondAction()
    var
        Host: TestPage "Repro NoSrc Host";
    begin
        Host.OpenEdit();
        Host.Build.Invoke();
        Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        if not Host.Lines.First() then
            Error('No row for SADDLE before the second action');

        Host.Build.Invoke();

        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        if not Host.Lines.First() then
            Error('No row for WHEEL after the second action');
        Host.Close();
    end;
}
