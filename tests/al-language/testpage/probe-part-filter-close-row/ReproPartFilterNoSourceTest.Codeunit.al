// The test filters a part of a page without a source table after the part updated itself.
namespace Repro.PartFilterNoSource;

using System.TestLibraries.Utilities;

codeunit 69155 "Repro Part Filter NoSrc Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure FilterOnThePartAfterTheActionThatUpdatedIt()
    var
        Host: TestPage "Repro NoSrc Host";
    begin
        Host.OpenEdit();
        Host.Build.Invoke();
        Host.Lines.Filter.SetFilter("Component No.", 'SADDLE');
        Assert.IsTrue(Host.Lines.First(), 'A row for SADDLE');
        Assert.AreEqual('SADDLE', Host.Lines."Component No.".Value(), 'The row First() found');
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
        Assert.IsTrue(Host.Lines.First(), 'A row for SADDLE before the second action');

        Host.Build.Invoke();

        Host.Lines.Filter.SetFilter("Component No.", 'WHEEL');
        Assert.IsTrue(Host.Lines.First(), 'A row for WHEEL after the second action');
        Host.Close();
    end;
}
