// Business Central runs the action, shows its message and closes the list.
namespace Repro.CloseOtherRow;

codeunit 68095 "Repro Close Other Row Test"
{
    Subtype = Test;
    TestPermissions = Disabled;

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
        if GetLastErrorCode() <> 'TestPageNotOpened' then
            Error('Unexpected error %1: %2', GetLastErrorCode(), GetLastErrorText());
    end;

    [MessageHandler]
    procedure RowsMessageHandler(Message: Text[1024])
    begin
        if Message <> '2 rows' then
            Error('Unexpected message %1', Message);
    end;
}
