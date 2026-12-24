// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the OVM Cell objects (OVMCell*.al)
// Probe (al-runner issues 11408 and 11444): which subscribers without members run and what each reads. A Manual subscriber
// that is not bound, alone or beside a static one; a page publisher; two and three static subscribers that each add one.
// MP publishes `var Value: Option`, WP publishes `var Value: Option First,Second,Third`.
codeunit 83178 "OVM Cell Subscriber Tests"
{
    Subtype = Test;

    var
        GRow: Record "OVM Cell Row";

    [Test]
    procedure StaticAndManual_NeverBound_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        Clear(Seen);
        V := V::Second;
        MP.SM(V, 2, Seen);
        Observer.Observe('MP.SM unbound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        O := O::Beta;
        MP.SM(O, 2, Seen);
        Observer.Observe('MP.SM unbound caller=otherlist m2', Seen + ' after=' + Format(O) + '/' + Format(O, 0, 2));
        Observer.Expect('MP.SM unbound caller=same m2', 'A[Second/1] after=Third/2');
        Observer.Expect('MP.SM unbound caller=otherlist m2', 'A[Beta/1] after=Gamma/2');
        Observer.Verify();
    end;

    [Test]
    procedure StaticAndManual_Bound_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        BindSubscription(ManA);
        Clear(Seen);
        V := V::Second;
        MP.SM(V, 2, Seen);
        Observer.Observe('MP.SM bound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('MP.SM bound caller=same m2', 'A[Second/1]MA[Third/2] after=Third/2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualOnly_NeverBound_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        Clear(Seen);
        V := V::Second;
        MP.AM(V, 2, Seen);
        Observer.Observe('MP.AM unbound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        M := 1;
        MP.AM(M, 2, Seen);
        Observer.Observe('MP.AM unbound caller=memberless m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Observer.Expect('MP.AM unbound caller=same m2', ' after=Second/1');
        Observer.Expect('MP.AM unbound caller=memberless m2', ' after=1/1');
        Observer.Verify();
    end;

    [Test]
    procedure ManualOnly_UnboundAgain_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        BindSubscription(ManA);
        UnbindSubscription(ManA);
        Clear(Seen);
        V := V::Second;
        MP.AM(V, 2, Seen);
        Observer.Observe('MP.AM unboundagain caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('MP.AM unboundagain caller=same m2', ' after=Second/1');
        Observer.Verify();
    end;

    [Test]
    procedure StaticAndManual_NeverBound_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        Clear(Seen);
        V := V::Second;
        WP.SM(V, 2, Seen);
        Observer.Observe('WP.SM unbound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        O := O::Beta;
        WP.SM(O, 2, Seen);
        Observer.Observe('WP.SM unbound caller=otherlist m2', Seen + ' after=' + Format(O) + '/' + Format(O, 0, 2));
        Clear(Seen);
        M := 1;
        WP.SM(M, 2, Seen);
        Observer.Observe('WP.SM unbound caller=memberless m2', Seen + ' after=' + Format(M) + '/' + Format(M, 0, 2));
        Observer.Expect('WP.SM unbound caller=same m2', 'A[Second/1] after=Third/2');
        Observer.Expect('WP.SM unbound caller=otherlist m2', 'A[Second/1] after=Gamma/2');
        Observer.Expect('WP.SM unbound caller=memberless m2', 'A[Second/1] after=2/2');
        Observer.Verify();
    end;

    [Test]
    procedure StaticAndManual_Bound_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        BindSubscription(ManA);
        Clear(Seen);
        V := V::Second;
        WP.SM(V, 2, Seen);
        Observer.Observe('WP.SM bound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        O := O::Beta;
        WP.SM(O, 2, Seen);
        Observer.Observe('WP.SM bound caller=otherlist m2', Seen + ' after=' + Format(O) + '/' + Format(O, 0, 2));
        Observer.Expect('WP.SM bound caller=same m2', 'A[Second/1]MA[Third/2] after=Third/2');
        Observer.Expect('WP.SM bound caller=otherlist m2', 'A[Second/1]MA[Third/2] after=Gamma/2');
        Observer.Verify();
    end;

    [Test]
    procedure ManualOnly_NeverBound_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        Clear(Seen);
        V := V::Second;
        WP.AM(V, 2, Seen);
        Observer.Observe('WP.AM unbound caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        O := O::Beta;
        WP.AM(O, 2, Seen);
        Observer.Observe('WP.AM unbound caller=otherlist m2', Seen + ' after=' + Format(O) + '/' + Format(O, 0, 2));
        Observer.Expect('WP.AM unbound caller=same m2', ' after=Second/1');
        Observer.Expect('WP.AM unbound caller=otherlist m2', ' after=Beta/1');
        Observer.Verify();
    end;

    [Test]
    procedure ManualOnly_UnboundAgain_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        BindSubscription(ManA);
        UnbindSubscription(ManA);
        Clear(Seen);
        V := V::Second;
        WP.AM(V, 2, Seen);
        Observer.Observe('WP.AM unboundagain caller=same m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('WP.AM unboundagain caller=same m2', ' after=Second/1');
        Observer.Verify();
    end;

    [Test]
    procedure StaticAndManualWithMembers_NeverBound_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        O: Option Alpha,Beta,Gamma;
        M: Option;
        ManA: Codeunit "OVM Cell Manual A";
        ManM: Codeunit "OVM Cell Manual Members";
    begin
        Clear(Seen);
        O := O::Beta;
        WP.SMM(O, 2, Seen);
        Observer.Observe('WP.SMM unbound caller=otherlist m2', Seen + ' after=' + Format(O) + '/' + Format(O, 0, 2));
        Observer.Expect('WP.SMM unbound caller=otherlist m2', 'SM[Second/1] after=Gamma/2');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_ManualNeverBound()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "OVM Cell Page";
        Seen: Text;
        V: Option First,Second,Third;
        Man: Codeunit "OVM Cell Page Manual";
    begin
        Clear(Seen);
        V := V::Second;
        P.RaiseMem(V, Seen);
        Observer.Observe('page RaiseMem unbound', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        P.RaiseWith(V, Seen);
        Observer.Observe('page RaiseWith unbound', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('page RaiseMem unbound', ' after=Second/1');
        Observer.Expect('page RaiseWith unbound', ' after=Second/1');
        Observer.Verify();
    end;

    [Test]
    procedure PagePublisher_ManualBound()
    var
        Observer: Codeunit "Probe Observer";
        P: Page "OVM Cell Page";
        Seen: Text;
        V: Option First,Second,Third;
        Man: Codeunit "OVM Cell Page Manual";
    begin
        BindSubscription(Man);
        Clear(Seen);
        V := V::Second;
        P.RaiseMem(V, Seen);
        Observer.Observe('page RaiseMem bound', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        P.RaiseWith(V, Seen);
        Observer.Observe('page RaiseWith bound', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('page RaiseMem bound', 'P[Second/1] after=Third/2');
        Observer.Expect('page RaiseWith bound', 'P[Second/1] after=Third/2');
        Observer.Verify();
    end;

    [Test]
    procedure TwoStaticSubscribers_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        M: Option;
        Row: Record "OVM Cell Row";
    begin
        Clear(Seen);
        V := V::Second;
        MP.E2(V, 0, Seen);
        Observer.Observe('E2 local m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        MP.E2(V, 100, Seen);
        Observer.Observe('E2 local m100', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        MP.E2(V, 7, Seen);
        Observer.Observe('E2 local m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        MP.E2(GRow.Opt, 100, Seen);
        Observer.Observe('E2 global field m100', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('E2 local m0', 'A[Second/1]B[Second/1] after=Second/1');
        Observer.Expect('E2 local m100', 'A[Second/1]B[Third/2] after=First/0');
        Observer.Expect('E2 local m7', 'A[Second/1]B[7/7] after=7/7');
        Observer.Expect('E2 global field m100', 'A[Second/1]B[Third/2] after=First/0');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeStaticSubscribers_MemberlessPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        M: Option;
        Row: Record "OVM Cell Row";
    begin
        Clear(Seen);
        V := V::Second;
        MP.E3(V, 0, Seen);
        Observer.Observe('E3 local m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        MP.E3(V, 100, Seen);
        Observer.Observe('E3 local m100', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        MP.E3(V, 7, Seen);
        Observer.Observe('E3 local m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        MP.E3(GRow.Opt, 100, Seen);
        Observer.Observe('E3 global field m100', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('E3 local m0', 'A[Second/1]B[Second/1]C[Second/1] after=Second/1');
        Observer.Expect('E3 local m100', 'A[Second/1]B[Third/2]C[First/0] after=Second/1');
        Observer.Expect('E3 local m7', 'A[Second/1]B[7/7]C[7/7] after=7/7');
        Observer.Expect('E3 global field m100', 'A[Second/1]B[Third/2]C[First/0] after=Second/1');
        Observer.Verify();
    end;

    [Test]
    procedure TwoStaticSubscribers_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        M: Option;
        Row: Record "OVM Cell Row";
    begin
        Clear(Seen);
        V := V::Second;
        WP.E2(V, 0, Seen);
        Observer.Observe('E2 local m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        WP.E2(V, 100, Seen);
        Observer.Observe('E2 local m100', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        WP.E2(V, 7, Seen);
        Observer.Observe('E2 local m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        WP.E2(GRow.Opt, 100, Seen);
        Observer.Observe('E2 global field m100', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('E2 local m0', 'A[Second/1]B[Second/1] after=Second/1');
        Observer.Expect('E2 local m100', 'A[Second/1]B[Third/2] after=First/0');
        Observer.Expect('E2 local m7', 'A[Second/1]B[7/7] after=7/7');
        Observer.Expect('E2 global field m100', 'A[Second/1]B[Third/2] after=First/0');
        Observer.Verify();
    end;

    [Test]
    procedure ThreeStaticSubscribers_WithMembersPublisher()
    var
        Observer: Codeunit "Probe Observer";
        MP: Codeunit "OVM Cell MP";
        WP: Codeunit "OVM Cell WP";
        Seen: Text;
        V: Option First,Second,Third;
        M: Option;
        Row: Record "OVM Cell Row";
    begin
        Clear(Seen);
        V := V::Second;
        WP.E3(V, 0, Seen);
        Observer.Observe('E3 local m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        WP.E3(V, 100, Seen);
        Observer.Observe('E3 local m100', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        V := V::Second;
        WP.E3(V, 7, Seen);
        Observer.Observe('E3 local m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Clear(Seen);
        GRow.Opt := GRow.Opt::Second;
        WP.E3(GRow.Opt, 100, Seen);
        Observer.Observe('E3 global field m100', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('E3 local m0', 'A[Second/1]B[Second/1]C[Second/1] after=Second/1');
        Observer.Expect('E3 local m100', 'A[Second/1]B[Third/2]C[First/0] after=Second/1');
        Observer.Expect('E3 local m7', 'A[Second/1]B[7/7]C[7/7] after=7/7');
        Observer.Expect('E3 global field m100', 'A[Second/1]B[Third/2]C[First/0] after=Second/1');
        Observer.Verify();
    end;

}
