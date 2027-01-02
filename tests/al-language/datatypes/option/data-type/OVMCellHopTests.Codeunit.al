// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/option/option-data-type
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the OVM Cell Hop objects (OVMCellHop*.al)
// Probe (al-runner issues 11408 and 11444): a memberless local, or a global record's field, handed through a `var`
// parameter with members to one static subscriber without members, by the kind of event that raises it.
codeunit 89125 "OVM Cell Hop Tests"
{
    Subtype = Test;

    var
        GRow: Record "OVM Cell Hop Row";

    [Test]
    procedure MemberlessLocal_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaPlain(V, 0, Seen);
        Observer.Observe('Plain memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Plain memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaPlain(V, 2, Seen);
        Observer.Observe('Plain memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Plain memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaPlain(V, 7, Seen);
        Observer.Observe('Plain memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Plain memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Business()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaBusiness(V, 0, Seen);
        Observer.Observe('Business memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Business memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaBusiness(V, 2, Seen);
        Observer.Observe('Business memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Business memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaBusiness(V, 7, Seen);
        Observer.Observe('Business memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Business memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Internal()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaInternal(V, 0, Seen);
        Observer.Observe('Internal memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Internal memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaInternal(V, 2, Seen);
        Observer.Observe('Internal memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Internal memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaInternal(V, 7, Seen);
        Observer.Observe('Internal memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Internal memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Sender()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaSender(V, 0, Seen);
        Observer.Observe('Sender memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Sender memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaSender(V, 2, Seen);
        Observer.Observe('Sender memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Sender memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaSender(V, 7, Seen);
        Observer.Observe('Sender memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Sender memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Isolated()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaIsolated(V, 0, Seen);
        Observer.Observe('Isolated memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Isolated memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaIsolated(V, 2, Seen);
        Observer.Observe('Isolated memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Isolated memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaIsolated(V, 7, Seen);
        Observer.Observe('Isolated memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Isolated memberless local hop m7', '[Second/1] after=7/7');
        Clear(Seen);
        V := 1;
        ViaIsolated(V, 90, Seen);
        Observer.Observe('Isolated memberless local hop m90', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Isolated memberless local hop m90', '[Second/1] after=2/2');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Second()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaSecond(V, 0, Seen);
        Observer.Observe('Second memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Second memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaSecond(V, 2, Seen);
        Observer.Observe('Second memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Second memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaSecond(V, 7, Seen);
        Observer.Observe('Second memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Second memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Table()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option;
    begin
        Clear(Seen);
        V := 1;
        ViaTable(V, 0, Seen);
        Observer.Observe('Table memberless local hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Table memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        V := 1;
        ViaTable(V, 2, Seen);
        Observer.Observe('Table memberless local hop m2', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Table memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        V := 1;
        ViaTable(V, 7, Seen);
        Observer.Observe('Table memberless local hop m7', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Table memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalRecordField_Business()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
    begin
        Clear(Seen);
        GRow.Opt := 1;
        ViaBusiness(GRow.Opt, 0, Seen);
        Observer.Observe('Business global field hop m0', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Business global field hop m0', '[Second/1] after=Second/1');
        Clear(Seen);
        GRow.Opt := 1;
        ViaBusiness(GRow.Opt, 2, Seen);
        Observer.Observe('Business global field hop m2', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Business global field hop m2', '[Second/1] after=Third/2');
        Clear(Seen);
        GRow.Opt := 1;
        ViaBusiness(GRow.Opt, 7, Seen);
        Observer.Observe('Business global field hop m7', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Business global field hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure GlobalRecordField_Plain()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
    begin
        Clear(Seen);
        GRow.Opt := 1;
        ViaPlain(GRow.Opt, 0, Seen);
        Observer.Observe('Plain global field hop m0', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Plain global field hop m0', '[Second/1] after=Second/1');
        Clear(Seen);
        GRow.Opt := 1;
        ViaPlain(GRow.Opt, 2, Seen);
        Observer.Observe('Plain global field hop m2', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Plain global field hop m2', '[Second/1] after=Third/2');
        Clear(Seen);
        GRow.Opt := 1;
        ViaPlain(GRow.Opt, 7, Seen);
        Observer.Observe('Plain global field hop m7', Seen + ' after=' + Format(GRow.Opt) + '/' + Format(GRow.Opt, 0, 2));
        Observer.Expect('Plain global field hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MembersLocalSeven_Second()
    var
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        V: Option First,Second,Third;
    begin
        Clear(Seen);
        V := 7;
        ViaSecond(V, 0, Seen);
        Observer.Observe('Second members local=7 hop m0', Seen + ' after=' + Format(V) + '/' + Format(V, 0, 2));
        Observer.Expect('Second members local=7 hop m0', '[7/7] after=7/7');
        Observer.Verify();
    end;

    [Test]
    procedure MemberlessLocal_Page()
    var
        P: Page "OVM Cell Hop Page";
        Observer: Codeunit "Probe Observer";
        Seen: Text;
        After: Text;
    begin
        Clear(Seen);
        After := P.HopOwnLocal(0, Seen);
        Observer.Observe('Page memberless local hop m0', Seen + ' after=' + After);
        Observer.Expect('Page memberless local hop m0', '[Second/1] after=1/1');
        Clear(Seen);
        After := P.HopOwnLocal(2, Seen);
        Observer.Observe('Page memberless local hop m2', Seen + ' after=' + After);
        Observer.Expect('Page memberless local hop m2', '[Second/1] after=2/2');
        Clear(Seen);
        After := P.HopOwnLocal(7, Seen);
        Observer.Observe('Page memberless local hop m7', Seen + ' after=' + After);
        Observer.Expect('Page memberless local hop m7', '[Second/1] after=7/7');
        Observer.Verify();
    end;

    local procedure ViaPlain(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.PlainEvent(V, Mode, Seen);
    end;

    local procedure ViaBusiness(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.BusinessEvent(V, Mode, Seen);
    end;

    local procedure ViaInternal(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.InternalEvent(V, Mode, Seen);
    end;

    local procedure ViaSender(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.SenderEvent(V, Mode, Seen);
    end;

    local procedure ViaIsolated(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
    begin
        P.IsolatedEvent(V, Mode, Seen);
    end;

    local procedure ViaSecond(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Codeunit "OVM Cell Hop Pub";
        Other: Option First,Second,Third;
    begin
        Other := Other::Second;
        P.SecondEvent(V, Other, Mode, Seen);
    end;

    local procedure ViaTable(var V: Option First,Second,Third; Mode: Integer; var Seen: Text)
    var
        P: Record "OVM Cell Hop Row";
    begin
        P.Hop(V, Mode, Seen);
    end;
}
