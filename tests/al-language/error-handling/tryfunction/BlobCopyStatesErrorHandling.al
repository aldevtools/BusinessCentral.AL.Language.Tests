// Split from BlobCopyStates.al (corpus restructure): the tests of this file that belong to error-handling/tryfunction.

codeunit 50131 "LT BC3 Calls Err"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT BC3 Lib";

    [TryFunction]
    local procedure TryByValue(R: Record "LT BC3 Row"; var AtEntry: Text; var AfterWrite: Text)
    begin
        AtEntry := L.Rd(R);
        L.W(R, 'zz');
        AfterWrite := L.Rd(R);
    end;

    [TryFunction]
    local procedure TryByVar(var R: Record "LT BC3 Row"; var AtEntry: Text; var AfterWrite: Text)
    begin
        AtEntry := L.Rd(R);
        L.W(R, 'zz');
        AfterWrite := L.Rd(R);
    end;

    local procedure TryCall(var Observer: Codeunit "Probe Observer"; S: Integer; ByVar: Boolean)
    var
        Src: Record "LT BC3 Row";
        A: Text;
        B: Text;
        P: Text;
        Ok: Boolean;
    begin
        L.Reset();
        P := 'try ' + L.StateName(S) + ' ';
        if ByVar then
            P := 'tryvar ' + L.StateName(S) + ' ';
        L.Prepare(Src, S, 30);
        if ByVar then
            Ok := TryByVar(Src, A, B)
        else
            Ok := TryByValue(Src, A, B);
        Observer.Observe(P + 'ok', Format(Ok));
        Observer.Observe(P + 'in entry', A);
        Observer.Observe(P + 'in w', B);
        Observer.Observe(P + 'src', L.Rd(Src));
        L.Persist(Src, S);
        Observer.Observe(P + 'row', L.Stored(30));
    end;

    [Test]
    procedure TryFunction_ByValue_Mem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCall(Observer, 1, false);
        Observer.Expect('try mem ok', 'Yes');
        Observer.Expect('try mem in entry', 'hv:alpha');
        Observer.Expect('try mem in w', 'hv:zzpha');
        Observer.Expect('try mem src', 'hv:alpha');
        Observer.Expect('try mem row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure TryFunction_ByValue_Ins()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCall(Observer, 2, false);
        Observer.Expect('try ins ok', 'Yes');
        Observer.Expect('try ins in entry', 'hv:alpha');
        Observer.Expect('try ins in w', 'hv:zzpha');
        Observer.Expect('try ins src', 'hv:alpha');
        Observer.Expect('try ins row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure TryFunction_ByValue_Get()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCall(Observer, 4, false);
        Observer.Expect('try get ok', 'Yes');
        Observer.Expect('try get in entry', 'hv:');
        Observer.Expect('try get in w', 'hv:zz');
        Observer.Expect('try get src', 'hv:');
        Observer.Expect('try get row', 'hv: hv:alpha');
        Observer.Verify();
    end;

    [Test]
    procedure TryFunction_ByVar_Mem()
    var
        Observer: Codeunit "Probe Observer";
    begin
        TryCall(Observer, 1, true);
        Observer.Expect('tryvar mem ok', 'Yes');
        Observer.Expect('tryvar mem in entry', 'hv:alpha');
        Observer.Expect('tryvar mem in w', 'hv:zzpha');
        Observer.Expect('tryvar mem src', 'hv:zzpha');
        Observer.Expect('tryvar mem row', 'hv: hv:zzpha');
        Observer.Verify();
    end;
}
