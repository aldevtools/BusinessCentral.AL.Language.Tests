// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/codeunit/codeunit-company-triggers
// Scope: in-scope
// The order in which BC runs the "Company Triggers" OnCompanyOpen and OnCompanyOpenCompleted subscribers of several apps in the test
// session (al-runner issue 12125). Every app notes its turn in memory (codeunit 50293 of fixture app O); nothing is written to the database.
//
// Apps, app id (first four characters), subscriber codeunit ids, dependencies on each other:
//   M    0b3f  61195, 61196 (61196 declared first)  A
//   X    1a2b  50289   O
//   Y    2a2b  50288   O, S
//   S    3a2b  50290   O
//   W    4a2b  50287   O
//   T    a1b2  68900   A, B, C, D (this app)
//   B    c87c  54080   A
//   A    cd6a  54060   -
//   C    0df0  79964   D, B, A, declared in this order
//   D    e92b  86540   A
//   SYS  Microsoft's subscriber in System Application, seen through codeunit "System Initialization".
//
// Measured with standalone apps that carry these ids and dependencies on BC 27.5, 28.5 and 29.0, both events the same:
//   Microsoft first; then the apps by app id as text, ascending, each after its dependencies (also taken by id); inside one app by
//   codeunit id. Publish order, app name, publisher and codeunit id across apps do not decide it.
// BC versions: 27 - 29

codeunit 68901 "LT CO App Order Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure OnCompanyOpenRunsAllAppsInOneFixedOrder()
    begin
        Assert.AreEqual(FullOrder(), Order(1), 'OnCompanyOpen: subscriber order of all apps');
    end;

    [Test]
    procedure OnCompanyOpenCompletedRunsAllAppsInTheSameOrder()
    begin
        Assert.AreEqual(FullOrder(), Order(2), 'OnCompanyOpenCompleted: subscriber order of all apps');
    end;

    [Test]
    procedure MicrosoftSubscriberRunsBeforeOtherApps()
    begin
        // X does not depend on System Application and its id sorts before that app's id.
        AssertOrder('SYS;X;', 'Microsoft runs before an app that does not depend on it');
    end;

    [Test]
    procedure IndependentAppsRunByAppIdAsText()
    begin
        // No dependency between M (0b3f), X (1a2b) and W (4a2b). M is published last and W has the lowest codeunit id.
        AssertOrder('M61195;X;W;', 'independent apps run by app id, ascending');
    end;

    [Test]
    procedure DependenciesRunBeforeTheAppThatNeedsThem()
    begin
        AssertOrder('S;Y;', 'S runs before Y (lower id), which depends on it');
        AssertOrder('A;M61195;', 'A runs before M (lower id), which depends on it');
        AssertOrder('B;D;C;', 'B and D run before C (lower id), which depends on them');
    end;

    [Test]
    procedure DependenciesRunByAppIdNotByDeclaration()
    begin
        // C declares D before B; B (c87c) sorts before D (e92b). Neither is needed by an app that runs before C.
        AssertOrder('B;D;', 'the dependencies of one app run by app id');
    end;

    [Test]
    procedure CodeunitsOfOneAppRunByCodeunitId()
    begin
        AssertOrder('M61195;M61196;', 'inside one app the lower codeunit id runs first');
    end;

    local procedure FullOrder(): Text
    begin
        exit('SYS;A;M61195;M61196;B;D;C;X;S;Y;W;T;');
    end;

    // Expected holds some of the tags; the observed order is reduced to the same tags, in both events.
    local procedure AssertOrder(Expected: Text; Message: Text)
    begin
        Assert.AreEqual(Expected, Only(Order(1), Expected), 'OnCompanyOpen: ' + Message);
        Assert.AreEqual(Expected, Only(Order(2), Expected), 'OnCompanyOpenCompleted: ' + Message);
    end;

    local procedure Only(Observed: Text; Wanted: Text) Result: Text
    var
        Tag: Text;
    begin
        foreach Tag in Observed.Split(';') do
            if (Tag <> '') and (';' + Wanted).Contains(';' + Tag + ';') then
                Result += Tag + ';';
    end;

    local procedure Order(EventNo: Integer) Result: Text
    var
        Cell: Record Integer;
        Position: Integer;
    begin
        for Position := 1 to 20 do begin
            Cell.Number := -(EventNo * 100 + Position);
            Codeunit.Run(50293, Cell);
            if Cell.Number = 0 then
                exit;
            Result += TagName(Cell.Number) + ';';
        end;
    end;

    local procedure TagName(Tag: Integer): Text
    var
        Names: Text;
    begin
        Names := 'SYS;A;M61195;M61196;B;D;C;X;S;Y;W;T';
        exit(Names.Split(';').Get(Tag));
    end;
}
