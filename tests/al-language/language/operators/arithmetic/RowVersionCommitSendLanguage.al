// Split from RowVersionCommitSend.al (corpus restructure): the tests of this file that belong to language/operators/arithmetic.

codeunit 50127 "RVC Commit Send Lang"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [TryFunction]
    local procedure TryVerify(var Observer: Codeunit "Probe Observer")
    begin
        Observer.Verify();
    end;

    [Test]
    procedure ReadSend_ThreeRows_FindMinus()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ReadSend(Observer, 'find-');
            Observer.Expect('read/found', 'Yes');
            Observer.Expect('read/id', '1');
            Observer.Expect('row1/counter', 'less');
            Observer.Expect('row1-counter', '-3');
            Observer.Expect('row2-row1', '1');
            Observer.Expect('row3-row2', '1');
            Observer.Expect('aftersend-row3', '1');
            Observer.Expect('seed/before', 'same');
            Observer.Expect('read/row', 'same');
            Observer.Expect('read-counter', '-3');
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;

    [Test]
    procedure ReadSend_ThreeRows_FindPlus()
    var
        Observer: Codeunit "Probe Observer";
        Steps: Codeunit "RVC Steps";
        Attempt: Integer;
    begin
        // Another session or a background task of the BC service can write while the test runs; a run that saw such a write is
        // repeated, a difference that is the same on every attempt still fails (issue 1063).
        for Attempt := 1 to 4 do begin
            Clear(Observer);
            Steps.ReadSend(Observer, 'find+');
            Observer.Expect('read/found', 'Yes');
            Observer.Expect('read/id', '3');
            Observer.Expect('row1/counter', 'less');
            Observer.Expect('row1-counter', '-3');
            Observer.Expect('row2-row1', '1');
            Observer.Expect('row3-row2', '1');
            Observer.Expect('aftersend-row3', '1');
            Observer.Expect('seed/before', 'same');
            Observer.Expect('read/row', 'same');
            Observer.Expect('read-counter', '-1');
            if TryVerify(Observer) then
                exit;
        end;
        Observer.Verify();
    end;
}
