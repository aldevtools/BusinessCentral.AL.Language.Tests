// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/enum/enum-ordinals-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); the enums 93966 to 93969, 93974 and 93975 and the enum extensions 93970 and
//   93976 to 93979 (XApp A), 54120 to 54126 and 93986 (XApp B) and 54160 (XApp D). Own object: codeunit 59200.
// local object: which apps extend the enum, and with which ids, is what the tests measure.
// Probe (AL Runner issue 10897): in which order does AL list the values of an enum that enum extensions of two or more apps extend? A
//   companion of ExtensionListOrder.al of corpus pull request 2338 (not merged yet): there the enum and all its extensions are in one app,
//   and the extensions go by object id.
// Every enum is in XApp A and has the value 0. XApp B depends on XApp A; XApp D depends on XApp A, and B and D do not depend on each other.
//   Where one app has two extensions of an enum, the one with the higher id comes first in its file.
//   BLow:   A 93979 (1), B 54120 (2)                      the id of B is lower
//   BHigh:  A 93970 (1), B 93986 (2)                      the id of B is higher
//   TwoInA: A 93978 (2) then 93977 (1), B 54121 (3)       out of id order inside A only
//   TwoInB: A 93976 (1), B 54123 (3) then 54122 (2)       out of id order inside B only
//   BAndD:  B 54124 (1), D 54160 (2)                      two apps that do not depend on each other
//   OnlyB:  B 54126 (2) then 54125 (1)                    an enum of another app, two extensions of one app
// Each cell reads Enum.Ordinals() (ordinals) and Enum.Names() (names), joined by commas.
// The candidate rules, each with another result over the cells:
//   rule                                          BLow    BHigh   TwoInA    TwoInB    BAndD   OnlyB
//   apps by dependency, by id inside an app       0,1,2   0,1,2   0,1,2,3   0,1,2,3   0,1,2   0,1,2
//   apps by dependency, by file inside an app     0,1,2   0,1,2   0,2,1,3   0,1,3,2   0,1,2   0,2,1
//   object id over all apps                       0,2,1   0,1,2   0,3,1,2   0,2,3,1   0,1,2   0,1,2
//   For BAndD the first two rules have no ground for B before D; BC lists B first.
// MEASURED, the same on 27.5, 28.5 and 29.0 (run 50238802320): the first rule, as for the fields of a table (FieldIndexExtensionApps.al of this
//   pull request).
// Not measured: the main test app's own extensions beside those of other apps, three apps on one path.
// BC versions: 27, 28, 29 by CI

codeunit 59200 "LT XAO Apps Order Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure JoinOrdinals(Ordinals: List of [Integer]) Joined: Text
    var
        Ordinal: Integer;
    begin
        foreach Ordinal in Ordinals do begin
            if Joined <> '' then
                Joined += ',';
            Joined += Format(Ordinal, 0, 9);
        end;
    end;

    local procedure JoinNames(Names: List of [Text]) Joined: Text
    var
        Name: Text;
    begin
        foreach Name in Names do begin
            if Joined <> '' then
                Joined += ',';
            Joined += Name;
        end;
    end;

    local procedure Check(Ordinals: List of [Integer]; Names: List of [Text]; ExpectedOrdinals: Text; ExpectedNames: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('ordinals', JoinOrdinals(Ordinals));
        Observer.Observe('names', JoinNames(Names));
        Observer.Expect('ordinals', ExpectedOrdinals);
        Observer.Expect('names', ExpectedNames);
        Observer.Verify();
    end;

    [Test]
    procedure Order_BLow()
    // CLAIM: an extension of XApp B with a lower id than that of XApp A comes after it.
    begin
        Check(Enum::"FIX XA Order B Low".Ordinals(), Enum::"FIX XA Order B Low".Names(), '0,1,2', 'Zero,A1,B2');
    end;

    [Test]
    procedure Order_BHigh()
    // CLAIM: an extension of XApp B with a higher id than that of XApp A comes after it.
    begin
        Check(Enum::"FIX XA Order B High".Ordinals(), Enum::"FIX XA Order B High".Names(), '0,1,2', 'Zero,A1,B2');
    end;

    [Test]
    procedure Order_TwoInA()
    // CLAIM: the two extensions of XApp A go by id, then the one of XApp B.
    begin
        Check(Enum::"FIX XA Order Two In A".Ordinals(), Enum::"FIX XA Order Two In A".Names(), '0,1,2,3', 'Zero,A1,A2,B3');
    end;

    [Test]
    procedure Order_TwoInB()
    // CLAIM: the extension of XApp A, then the two of XApp B by id.
    begin
        Check(Enum::"FIX XA Order Two In B".Ordinals(), Enum::"FIX XA Order Two In B".Names(), '0,1,2,3', 'Zero,A1,B2,B3');
    end;

    [Test]
    procedure Order_BAndD()
    // CLAIM: the extension of XApp B comes before that of XApp D.
    begin
        Check(Enum::"FIX XA Order B And D".Ordinals(), Enum::"FIX XA Order B And D".Names(), '0,1,2', 'Zero,B1,D2');
    end;

    [Test]
    procedure Order_OnlyB()
    // CLAIM: two extensions of XApp B of an enum of XApp A go by id.
    begin
        Check(Enum::"FIX XA Order Only B".Ordinals(), Enum::"FIX XA Order Only B".Names(), '0,1,2', 'Zero,B1,B2');
    end;
}
