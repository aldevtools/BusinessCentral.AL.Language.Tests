// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the fixture apps tests/al-language-subord-lg .. -b5 (objects 62840..62865).
// Probe: al-runner issue 10149, review of al-runner PR 10138. The order in which the subscribers of one event run when Microsoft apps
//   and corpus apps subscribe to it. The fixtures are 16 corpus apps in five dependency forms: E (`application` floor, System
//   Application, the log app), F (floor and the log app only), H (declares System Application and Base Application, no `application`),
//   S (declares System Application only), B (declares System Application and Business Foundation). The first group of their app id
//   goes from below Base Application's id (437dbf0e) to above Business Foundation's (f3552374): E0 F0 H0 S0 B0 start with 10, E1 50
//   (NZ 51 and NA 52: names "OA Name Z" and "OA Name A", in the opposite order of their names), E2 70, E3 a0, E4 e0, E5 F5 H5 S5 B5
//   f8. Each subscribes to: the event OnGetPerCompanyUpgradeTags of System Application's codeunit "Upgrade Tag" (System
//   Application, Business Foundation and Base Application subscribe to it too, each adding upgrade tags to the list), the integration
//   event OnPingI and the business event OnPingB of the log app, and (the forms that see Base Application: E, F, H) the integration
//   event OnAfterTableSignFactor of Base Application's codeunit "Item Tracking Doc. Management" (Base Application's own subscriber
//   sets Sign to -1 for table Posted Assembly Line). A subscriber of the tag event logs which known upgrade tags of the three
//   Microsoft apps are in the list when it runs: a = System Application (UpgradeTagsInitialized), b = System Application
//   (MoveUserLogin), f = Business Foundation (AddImplementationExtensibility), x and y = Base Application, c = the list is as long as it
//   was for the first corpus subscriber (no Microsoft subscriber ran in between).
// Facts (BC 27.5, 28.5 and 29.0 as standalone apps, identical; the corpus case before the PR run on 29.0):
//   - every subscriber of System Application, Business Foundation and Base Application runs before every corpus app's subscriber, for
//     every id (also an id below Base Application's, and one above Business Foundation's) and every dependency form, for the
//     tag event of System Application's publisher and for the Base Application event (Tags_Order, BaseAppSign_Order).
//   - the corpus apps run in ascending app id (the first group as an unsigned number), the app name does not matter, the order
//     is the same for an integration event and a business event of a corpus app (PingIntegration_Order, PingBusiness_Order).
//   - a Base Application event no Base Application subscriber handles: the same corpus order, Sign stays 0 for every subscriber.
//   - the publish order of the fixtures does not change any of it (measured as standalone apps with the fixtures published in the
//     reverse order).
// Not in this case: a Business Foundation publisher (no event of it has a Microsoft subscriber with an effect AL can read); a
//   Microsoft business event (the Microsoft source has none); a corpus app that Microsoft apps depend on (not possible).
// BC versions: 27 - 29

codeunit 62880 "OA Order Tests"
{
    Subtype = Test;

    [Test]
    procedure Tags_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "OA Pub";
    begin
        Observer.Observe('order', Pub.RaiseTags());
        Observer.Expect('order', 'E0(a,b,f,x,y,c);F0(a,b,f,x,y,c);H0(a,b,f,x,y,c);S0(a,b,f,x,y,c);B0(a,b,f,x,y,c);E1(a,b,f,x,y,c);NZ(a,b,f,x,y,c);NA(a,b,f,x,y,c);E2(a,b,f,x,y,c);E3(a,b,f,x,y,c);E4(a,b,f,x,y,c);E5(a,b,f,x,y,c);F5(a,b,f,x,y,c);H5(a,b,f,x,y,c);S5(a,b,f,x,y,c);B5(a,b,f,x,y,c);');
        Observer.Verify();
    end;

    [Test]
    procedure PingIntegration_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "OA Pub";
    begin
        Observer.Observe('order', Pub.PingI());
        Observer.Expect('order', 'E0;F0;H0;S0;B0;E1;NZ;NA;E2;E3;E4;E5;F5;H5;S5;B5;');
        Observer.Verify();
    end;

    [Test]
    procedure PingBusiness_Order()
    var
        Observer: Codeunit "Probe Observer";
        Pub: Codeunit "OA Pub";
    begin
        Observer.Observe('order', Pub.PingB());
        Observer.Expect('order', 'E0;F0;H0;S0;B0;E1;NZ;NA;E2;E3;E4;E5;F5;H5;S5;B5;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseAppSign_Order()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "OA Log";
        ItemTrackingDocManagement: Codeunit "Item Tracking Doc. Management";
        Result: Integer;
    begin
        Log.Take();
        Result := ItemTrackingDocManagement.TableSignFactor(Database::"Posted Assembly Line");
        Observer.Observe('result', Format(Result));
        Observer.Observe('order', Log.Take());
        Observer.Expect('result', '-1');
        Observer.Expect('order', 'E0=-1;F0=-1;H0=-1;E1=-1;NZ=-1;NA=-1;E2=-1;E3=-1;E4=-1;E5=-1;F5=-1;H5=-1;');
        Observer.Verify();
    end;

    [Test]
    procedure BaseAppSign_NoBaseSubscriber_Order()
    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "OA Log";
        ItemTrackingDocManagement: Codeunit "Item Tracking Doc. Management";
        Result: Integer;
    begin
        Log.Take();
        Result := ItemTrackingDocManagement.TableSignFactor(Database::"Warehouse Employee");
        Observer.Observe('result', Format(Result));
        Observer.Observe('order', Log.Take());
        Observer.Expect('result', '1');
        Observer.Expect('order', 'E0=0;F0=0;H0=0;E1=0;NZ=0;NA=0;E2=0;E3=0;E4=0;E5=0;F5=0;H5=0;');
        Observer.Verify();
    end;
}
