// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); OVM Memberless Publisher, OVM Memberless Static Sub, OVM Memberless Manual Sub;
//   table OVN Direct Row (OVNDirectPublisher.Codeunit.al)
// Probe (al-runner issue 11408): an Option variable with members First,Second,Third handed directly to an event publisher's
//   `var` Option parameter without members, with static and manual subscribers.
codeunit 75219 "OVM Direct Callers Tests"
{
    Subtype = Test;

    var
        GlobalV: Option First,Second,Third;

    [Test]
    procedure ManualBound_Local()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Manual: Codeunit "OVM Memberless Manual Sub";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        BindSubscription(Manual);
        V := V::Second;
        Publisher.OnManualOnly(V, 0, Seen);
        Observer.Observe('read saw', Seen);
        Observer.Observe('read after', Format(V) + '|' + Format(V, 0, 2));
        Clear(Seen);
        Publisher.OnManualOnly(V, 2, Seen);
        Observer.Observe('write saw', Seen);
        Observer.Observe('write after', Format(V) + '|' + Format(V, 0, 2));
        UnbindSubscription(Manual);
        Observer.Expect('read saw', '[m:Second|1]');
        Observer.Expect('read after', 'Second|1');
        Observer.Expect('write saw', '[m:Second|1>Third|2]');
        Observer.Expect('write after', 'Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualBound_ByValueParam()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Manual: Codeunit "OVM Memberless Manual Sub";
        Seen: Text;
        V: Option First,Second,Third;
        Inside: Text;
    begin
        BindSubscription(Manual);
        V := V::Second;
        Inside := WriteThroughManual(V, Seen);
        Observer.Observe('subscriber', Seen);
        Observer.Observe('inside', Inside);
        Observer.Observe('outer', Format(V) + '|' + Format(V, 0, 2));
        UnbindSubscription(Manual);
        Observer.Expect('subscriber', '[m:Second|1>Third|2]');
        Observer.Expect('inside', 'Third|2');
        Observer.Expect('outer', 'Second|1');
        Observer.Verify();
    end;

    [Test]
    procedure ManualNeverBound()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        V := V::Second;
        Publisher.OnManualOnly(V, 2, Seen);
        Observer.Observe('subscriber', Seen);
        Observer.Observe('after', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('subscriber', '');
        Observer.Expect('after', 'Second|1');
        Observer.Verify();
    end;

    [Test]
    procedure ManualUnboundAgain()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Manual: Codeunit "OVM Memberless Manual Sub";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        BindSubscription(Manual);
        UnbindSubscription(Manual);
        V := V::Second;
        Publisher.OnManualOnly(V, 2, Seen);
        Observer.Observe('subscriber', Seen);
        Observer.Observe('after', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('subscriber', '');
        Observer.Expect('after', 'Second|1');
        Observer.Verify();
    end;

    [Test]
    procedure ManualBoundTwice()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Manual: Codeunit "OVM Memberless Manual Sub";
        Manual2: Codeunit "OVM Memberless Manual Sub";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        BindSubscription(Manual);
        BindSubscription(Manual2);
        V := V::Second;
        Publisher.OnManualOnly(V, 2, Seen);
        Observer.Observe('one saw the caller value', Format(StrPos(Seen, '[m:Second|1>Third|2]') > 0, 0, 9));
        Observer.Observe('other saw the first write', Format(StrPos(Seen, '[m:Third|2>Third|2]') > 0, 0, 9));
        Observer.Observe('after', Format(V) + '|' + Format(V, 0, 2));
        UnbindSubscription(Manual);
        UnbindSubscription(Manual2);
        Observer.Expect('one saw the caller value', 'true');
        Observer.Expect('other saw the first write', 'true');
        Observer.Expect('after', 'Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure StaticAndManual()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Manual: Codeunit "OVM Memberless Manual Sub";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        BindSubscription(Manual);
        V := V::Second;
        Publisher.OnStaticAndManual(V, 0, Seen);
        Observer.Observe('read static', Format(StrPos(Seen, '[s:Second|1]') > 0, 0, 9));
        Observer.Observe('read manual', Format(StrPos(Seen, '[m:Second|1]') > 0, 0, 9));
        Observer.Observe('read after', Format(V) + '|' + Format(V, 0, 2));
        Clear(Seen);
        Publisher.OnStaticAndManual(V, 2, Seen);
        Observer.Observe('one saw the caller value', Format(StrPos(Seen, ':Second|1>Third|2]') > 0, 0, 9));
        Observer.Observe('other saw the first write', Format(StrPos(Seen, ':Third|2>Third|2]') > 0, 0, 9));
        Observer.Observe('write after', Format(V) + '|' + Format(V, 0, 2));
        UnbindSubscription(Manual);
        Observer.Expect('read static', 'true');
        Observer.Expect('read manual', 'true');
        Observer.Expect('read after', 'Second|1');
        Observer.Expect('one saw the caller value', 'true');
        Observer.Expect('other saw the first write', 'true');
        Observer.Expect('write after', 'Third|2');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_Local()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        V := V::Second;
        Clear(Seen);
        Publisher.OnStatic(V, 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(V) + '|' + Format(V, 0, 2));
        V := V::Second;
        Clear(Seen);
        Publisher.OnStatic(V, -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_ByValueParam()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
        V: Option First,Second,Third;
        Inside: Text;
    begin
        V := V::Second;
        Clear(Seen);
        Inside := WriteThroughStatic(V, 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 inside', Inside);
        Observer.Observe('write 7 outer', Format(V) + '|' + Format(V, 0, 2));
        V := V::Second;
        Clear(Seen);
        Inside := WriteThroughStatic(V, -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 inside', Inside);
        Observer.Observe('write -1 outer', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 inside', '7|7');
        Observer.Expect('write 7 outer', 'Second|1');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 inside', '-1|-1');
        Observer.Expect('write -1 outer', 'Second|1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_Global()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
    begin
        GlobalV := GlobalV::Second;
        Clear(Seen);
        Publisher.OnStatic(GlobalV, 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(GlobalV) + '|' + Format(GlobalV, 0, 2));
        GlobalV := GlobalV::Second;
        Clear(Seen);
        Publisher.OnStatic(GlobalV, -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(GlobalV) + '|' + Format(GlobalV, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_VarParam()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        V := V::Second;
        Clear(Seen);
        WriteThroughVar(V, 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(V) + '|' + Format(V, 0, 2));
        V := V::Second;
        Clear(Seen);
        WriteThroughVar(V, -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_NamedReturn()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        Clear(Seen);
        V := ReturnWritten(7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(V) + '|' + Format(V, 0, 2));
        Clear(Seen);
        V := ReturnWritten(-1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(V) + '|' + Format(V, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_LocalRecordField()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
        Row: Record "OVN Direct Row";
    begin
        Row.Opt := Row.Opt::Second;
        Clear(Seen);
        Publisher.OnStatic(Row.Opt, 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(Row.Opt) + '|' + Format(Row.Opt, 0, 2));
        Row.Opt := Row.Opt::Second;
        Clear(Seen);
        Publisher.OnStatic(Row.Opt, -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(Row.Opt) + '|' + Format(Row.Opt, 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    [Test]
    procedure OutsideMembers_LocalArrayElement()
    var
        Observer: Codeunit "Probe Observer";
        Publisher: Codeunit "OVM Memberless Publisher";
        Seen: Text;
        Arr: array[2] of Option First,Second,Third;
    begin
        Arr[2] := Arr[2]::Second;
        Clear(Seen);
        Publisher.OnStatic(Arr[2], 7, Seen);
        Observer.Observe('write 7 saw', Seen);
        Observer.Observe('write 7 after', Format(Arr[2]) + '|' + Format(Arr[2], 0, 2));
        Arr[2] := Arr[2]::Second;
        Clear(Seen);
        Publisher.OnStatic(Arr[2], -1, Seen);
        Observer.Observe('write -1 saw', Seen);
        Observer.Observe('write -1 after', Format(Arr[2]) + '|' + Format(Arr[2], 0, 2));
        Observer.Expect('write 7 saw', '[s:Second|1>7|7]');
        Observer.Expect('write 7 after', '7|7');
        Observer.Expect('write -1 saw', '[s:Second|1>-1|-1]');
        Observer.Expect('write -1 after', '-1|-1');
        Observer.Verify();
    end;

    local procedure WriteThroughManual(V: Option First,Second,Third; var Seen: Text): Text
    var
        Publisher: Codeunit "OVM Memberless Publisher";
    begin
        Publisher.OnManualOnly(V, 2, Seen);
        exit(Format(V) + '|' + Format(V, 0, 2));
    end;

    local procedure WriteThroughStatic(V: Option First,Second,Third; Write: Integer; var Seen: Text): Text
    var
        Publisher: Codeunit "OVM Memberless Publisher";
    begin
        Publisher.OnStatic(V, Write, Seen);
        exit(Format(V) + '|' + Format(V, 0, 2));
    end;

    local procedure WriteThroughVar(var V: Option First,Second,Third; Write: Integer; var Seen: Text)
    var
        Publisher: Codeunit "OVM Memberless Publisher";
    begin
        Publisher.OnStatic(V, Write, Seen);
    end;

    local procedure ReturnWritten(Write: Integer; var Seen: Text) V: Option First,Second,Third
    var
        Publisher: Codeunit "OVM Memberless Publisher";
    begin
        V := V::Second;
        Publisher.OnStatic(V, Write, Seen);
    end;
}
