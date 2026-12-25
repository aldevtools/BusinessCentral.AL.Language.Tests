// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-testisolation-property
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// Probe (al-runner PR 11666, the login held across test codeunits): which session state set by the login of a dependency app
//   (tests/al-language-held-state-login) later test codeunits read.
// Harness: BC 28+ legs run 87252 to 87255 and 87258 through the TestRunnerHub in one session, and 87256 and 87257 (TestPermissions =
//   NonRestrictive) through runner 130450 in one other session. The test codeunits exist only on BC 28+ (#if BC28PLUS).
// Measured on BC 28.5 (standalone app on a local BC on Linux, 2026-12-25):
//   - Hub, under Disabled, Codeunit and Function isolation: the language, the application area, the Random sequence (it goes on from
//     codeunit to codeunit), the filter in group 1 and the default table connections are those of the login. The last error, its code
//     and its call stack are empty.
//   - Runner 130450: language 1033 and an empty application area, although its login set both. The last error is empty. The Random
//     sequence, the group 1 filter and the table connections are those of its login.
//   - The encryption key exists and encryption is enabled everywhere (it is database state).
// Not measured: a login that creates the first encryption key (the database already had one), GetLastErrorObject (OnPrem only),
//   BC 27.5 (no TestRunnerHub).
// Object ids 87251-87258.
// BC versions: 27.5, 28.5, 29.0

codeunit 87251 "HLS Probe"
{
    procedure ObserveLogin(var Observer: Codeunit "Probe Observer")
    var
        State: Codeunit "HLS State";
    begin
        Observer.Observe('logins of the session', Format(State.GetLogins(), 0, 9));
        Observer.Observe('login encryption', Seen('ENCRYPTION'));
        Observer.Observe('login language before', Seen('LANGUAGE BEFORE'));
        Observer.Observe('login language', Seen('LANGUAGE'));
        Observer.Observe('login area before was set', Format(Seen('AREA BEFORE') <> '', 0, 9));
        Observer.Observe('login area', Seen('AREA'));
        Observer.Observe('login draw', Seen('DRAW'));
        Observer.Observe('login rows in group 1', Seen('ROWS'));
        Observer.Observe('login connection', Seen('CONNECTION'));
        Observer.Observe('login error', Seen('ERROR'));
        Observer.Observe('login error stack names the login', Seen('ERROR STACK'));
    end;

    local procedure Seen(Name: Code[30]): Text
    var
        Row: Record "HLS Seen";
    begin
        if Row.Get(SessionId(), Name) then
            exit(Row.Value);
        exit('no row');
    end;

    procedure ObserveState(var Observer: Codeunit "Probe Observer")
    var
        Row: Record "HLS Row";
        GroupFilter: Text;
        Count: Integer;
    begin
        Observer.Observe('language', Format(GlobalLanguage(), 0, 9));
        Observer.Observe('application area', ApplicationArea());
        Observer.Observe('last error text', GetLastErrorText());
        Observer.Observe('last error code', GetLastErrorCode());
        Observer.Observe('call stack is empty', Format(GetLastErrorCallStack() = '', 0, 9));
        Observer.Observe('call stack names the login', Format(StrPos(GetLastErrorCallStack(), 'HLS Login Subs') > 0, 0, 9));
        Observer.Observe('next draw', Format(Random(1000000), 0, 9));
        Count := Row.Count();
        Observer.Observe('rows a new variable counts', Format(Count, 0, 9));
        Row.FilterGroup(1);
        GroupFilter := Row.GetFilters();
        Row.FilterGroup(0);
        Observer.Observe('filters of a new variable in group 1', GroupFilter);
        Observer.Observe('has the registered CRM connection', Format(HasTableConnection(TableConnectionType::CRM, 'HLSCRM'), 0, 9));
        Observer.Observe('default CRM connection', GetDefaultTableConnection(TableConnectionType::CRM));
        Observer.Observe('default ExternalSQL connection', GetDefaultTableConnection(TableConnectionType::ExternalSQL));
        Observer.Observe('encryption enabled', Format(EncryptionEnabled(), 0, 9));
        Observer.Observe('encryption key exists', Format(EncryptionKeyExists(), 0, 9));
    end;
}

#if BC28PLUS
codeunit 87252 "HLS Anchor"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_Anchor_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '140908');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_Anchor_Login()
    begin
        Probe.ObserveLogin(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('login encryption', 'true true');
        Observer.Expect('login language before', '1033');
        Observer.Expect('login language', '1031');
        Observer.Expect('login area before was set', 'true');
        Observer.Expect('login area', '#Basic,#Suite');
        Observer.Expect('login draw', '668107');
        Observer.Expect('login rows in group 1', '2');
        Observer.Expect('login connection', 'true HLSCRM HLSSQL');
        Observer.Expect('login error', 'held login error | Dialog');
        Observer.Expect('login error stack names the login', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_Anchor_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '125519');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;
}

codeunit 87253 "HLS Read Disabled"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_Disabled_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '522765');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_Disabled_Login()
    begin
        Probe.ObserveLogin(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('login encryption', 'true true');
        Observer.Expect('login language before', '1033');
        Observer.Expect('login language', '1031');
        Observer.Expect('login area before was set', 'true');
        Observer.Expect('login area', '#Basic,#Suite');
        Observer.Expect('login draw', '668107');
        Observer.Expect('login rows in group 1', '2');
        Observer.Expect('login connection', 'true HLSCRM HLSSQL');
        Observer.Expect('login error', 'held login error | Dialog');
        Observer.Expect('login error stack names the login', 'true');
        Observer.Verify();
    end;
}

codeunit 87254 "HLS Read Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Codeunit;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_Codeunit_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '168435');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_Codeunit_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '262593');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;
}

codeunit 87255 "HLS Read Function"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Function;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_Function_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '724409');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_Function_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1031');
        Observer.Expect('application area', '#Basic,#Suite');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '512923');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;
}

codeunit 87256 "HLS Runner A"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_RunnerA_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '140908');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_RunnerA_Login()
    begin
        Probe.ObserveLogin(Observer);
        Observer.Expect('logins of the session', '1');
        Observer.Expect('login encryption', 'true true');
        Observer.Expect('login language before', '1033');
        Observer.Expect('login language', '1031');
        Observer.Expect('login area before was set', 'true');
        Observer.Expect('login area', '#Basic,#Suite');
        Observer.Expect('login draw', '668107');
        Observer.Expect('login rows in group 1', '2');
        Observer.Expect('login connection', 'true HLSCRM HLSSQL');
        Observer.Expect('login error', 'held login error | Dialog');
        Observer.Expect('login error stack names the login', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure HLS_RunnerA_Second()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '125519');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;
}

codeunit 87257 "HLS Runner B"
{
    Subtype = Test;
    TestPermissions = NonRestrictive;

    var
        Observer: Codeunit "Probe Observer";
        Probe: Codeunit "HLS Probe";

    [Test]
    procedure HLS_RunnerB_First()
    begin
        Probe.ObserveState(Observer);
        Observer.Expect('language', '1033');
        Observer.Expect('application area', '');
        Observer.Expect('last error text', '');
        Observer.Expect('last error code', '');
        Observer.Expect('call stack is empty', 'true');
        Observer.Expect('call stack names the login', 'false');
        Observer.Expect('next draw', '522765');
        Observer.Expect('rows a new variable counts', '2');
        Observer.Expect('filters of a new variable in group 1', 'No.: 1..2');
        Observer.Expect('has the registered CRM connection', 'true');
        Observer.Expect('default CRM connection', 'HLSCRM');
        Observer.Expect('default ExternalSQL connection', 'HLSSQL');
        Observer.Expect('encryption enabled', 'true');
        Observer.Expect('encryption key exists', 'true');
        Observer.Verify();
    end;
}

// The first draws after Randomize(42), to place the draws the other codeunits read.
codeunit 87258 "HLS Seed Reference"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure HLS_Seed_Draws()
    var
        Draws: Text;
        i: Integer;
    begin
        Randomize(42);
        for i := 1 to 16 do
            Draws += Format(Random(1000000), 0, 9) + ' ';
        Observer.Observe('draws after seed 42', Draws);
        Observer.Expect('draws after seed 42', '668107 140908 125519 522765 168435 262593 724409 512923 173652 761251 234589 257322 505604 320234 380970 260245 ');
        Observer.Verify();
    end;
}
#endif
