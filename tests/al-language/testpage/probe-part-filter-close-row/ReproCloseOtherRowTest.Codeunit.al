// Business Central runs the action, shows its message and closes the list.
namespace Repro.CloseOtherRow;

using System.TestLibraries.Utilities;

codeunit 68095 "Repro Close Other Row Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    [HandlerFunctions('RowsMessageHandler')]
    procedure TheActionClosesTheListAfterWalkingItsRows()
    var
        ReproCloseRow: Record "Repro Close Row";
        ReproCloseRows: TestPage "Repro Close Rows";
    begin
        ReproCloseRow."No." := 'A';
        ReproCloseRow.Insert();
        ReproCloseRow."No." := 'B';
        ReproCloseRow.Insert();
        ReproCloseRows.OpenView();
        ReproCloseRows.First();

        ReproCloseRows.WalkAndClose.Invoke();

        asserterror ReproCloseRows.Close();
        Assert.ExpectedErrorCode('TestPageNotOpen');
    end;

    [MessageHandler]
    procedure RowsMessageHandler(Message: Text[1024])
    begin
        Assert.AreEqual('2 rows', Message, 'The message of the action');
    end;
}
