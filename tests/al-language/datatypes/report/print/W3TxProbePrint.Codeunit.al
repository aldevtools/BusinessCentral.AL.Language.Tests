//sub:report
// TransactionType other than Update, and runs started while a write is pending (md:198 of the batch list).

codeunit 56698 "W3 Tx Probe Print"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Runner: Codeunit "W3 Runner";

    local procedure Seed()
    var
        Row: Record "W3 Row";
        Marker: Record "W3 Marker";
    begin
        Row.DeleteAll();
        Marker.DeleteAll();
        Row.Id := 1;
        Row.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryPrint()
    begin
        Report.Print(Report::"W3 Tx Plain", '', '');
    end;

    local procedure PendingWrite()
    var
        Marker: Record "W3 Marker";
    begin
        Marker.Id := 9;
        Marker.Tag := 'pending';
        Marker.Insert();
    end;

    [Test]
    procedure PendingWrite_Print()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Seed();
        PendingWrite();
        Ok := TryPrint();
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Verify();
    end;

    [Test]
    procedure NoPendingWrite_Print()
    var
        Observer: Codeunit "Probe Observer";
        Ok: Boolean;
    begin
        Seed();
        Ok := TryPrint();
        Observer.Observe('ok', Format(Ok));
        Observer.ObserveError('error');
        Observer.Expect('ok', 'Yes');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', '');
        Observer.Verify();
    end;
}
