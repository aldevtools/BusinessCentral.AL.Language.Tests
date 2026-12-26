// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/enum/enum-ordinals-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-extensible-enums
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160, support app); the enums 93966 to 93976 and the enum extensions 93960 to 93962, 93970 and
//   93974 to 93979 (XApp A), 54120 to 54131, 93986 and 93987 (XApp B) and 54160 and 54161 (XApp D). Own object: codeunit 59200.
// local object: which apps extend the enum, and with which ids, is what the tests measure.
// Probe (AL Runner issue 10897): in which order does AL list the values of an enum that enum extensions of two or more apps extend? A
//   companion of ExtensionListOrder.al of corpus pull request 2338 (not merged yet): there the enum and all its extensions are in one app,
//   and the extensions go by object id.
// Every enum is in XApp A and has the value 0. XApp B depends on XApp A; XApp D depends on XApp A, and B and D do not depend on each other.
//   Where one app has two extensions of an enum, the one with the higher id comes first in its file; IdOrdInA and IdOrdInB give their file order.
//   BLow:   A 93979 (1), B 54120 (2)                      the id of B is lower
//   BHigh:  A 93970 (1), B 93986 (2)                      the id of B is higher
//   TwoInA: A 93978 (2) then 93977 (1), B 54121 (3)       out of id order inside A only
//   TwoInB: A 93976 (1), B 54123 (3) then 54122 (2)       out of id order inside B only
//   BAndD:  B 54124 (1), D 54160 (2)                      two apps that do not depend on each other
//   OnlyB:  B 54126 (2) then 54125 (1)                    an enum of another app, two extensions of one app
//   BLowRev:  A 93975 (2), B 54127 (1)                    as BLow, but the app predicted first has the higher ordinal
//   BHighRev: A 93974 (2), B 93987 (1)                    as BHigh, the same
//   BAndDRev: B 54128 (2), D 54161 (1)                    as BAndD, the same
//   IdOrdInA: A 93961 (3) then 93962 (1) then 93960 (2)   id order, file order and ordinal order all differ, inside A
//   IdOrdInB: B 54130 (3) then 54131 (1) then 54129 (2)   the same inside B, on an enum of A
// Each cell reads Enum.Ordinals() (ordinals) and Enum.Names() (names), joined by commas.
// The candidate rules, each with another result over the cells:
//   rule                                          BLow    BHigh   TwoInA    TwoInB    BAndD   OnlyB
//   apps by dependency, by id inside an app       0,1,2   0,1,2   0,1,2,3   0,1,2,3   0,1,2   0,1,2
//   apps by dependency, by file inside an app     0,1,2   0,1,2   0,2,1,3   0,1,3,2   0,1,2   0,2,1
//   object id over all apps                       0,2,1   0,1,2   0,3,1,2   0,2,3,1   0,1,2   0,1,2
//   sorted by ordinal                             0,1,2   0,1,2   0,1,2,3   0,1,2,3   0,1,2   0,1,2
//   For BAndD the first two rules have no ground for B before D; BC lists B first.
//   In these six cells the value that the first rule puts first also has the lower ordinal, so they do not tell the first rule from
//   "sorted by ordinal" (corpus pull request 2369, review round 1, MED 1). The five cells below do:
//   rule                                          BLowRev  BHighRev  BAndDRev  IdOrdInA  IdOrdInB
//   apps by dependency, by id inside an app       0,2,1    0,2,1     0,2,1     0,2,3,1   0,2,3,1
//   apps by dependency, by file inside an app     0,2,1    0,2,1     0,2,1     0,3,1,2   0,3,1,2
//   object id over all apps                       0,1,2    0,2,1     0,2,1     0,2,3,1   0,2,3,1
//   sorted by ordinal                             0,1,2    0,1,2     0,1,2     0,1,2,3   0,1,2,3
// MEASURED on 28.5 and 29.0, the same on both, for the first six cells: the first rule or "sorted by ordinal", as for the fields of a table
//   (FieldIndexExtensionApps.al of this pull request). Not measured on 27.5 yet: there the cells sat in a shard that failed for another reason.
// PREDICTED, the five cells BLowRev to IdOrdInB, not run yet: the first rule (the apps in the order the fields of a table showed, by id
//   inside an app).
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
    // Measured on 28.5 and 29.0; the ordinal order gives the same list here, Order_BLowRev tells them apart.
    begin
        Check(Enum::"FIX XA Order B Low".Ordinals(), Enum::"FIX XA Order B Low".Names(), '0,1,2', 'Zero,A1,B2');
    end;

    [Test]
    procedure Order_BHigh()
    // CLAIM: an extension of XApp B with a higher id than that of XApp A comes after it.
    // Measured on 28.5 and 29.0; the ordinal order gives the same list here, Order_BHighRev tells them apart.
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
    // Measured on 28.5 and 29.0; the ordinal order gives the same list here, Order_BAndDRev tells them apart.
    begin
        Check(Enum::"FIX XA Order B And D".Ordinals(), Enum::"FIX XA Order B And D".Names(), '0,1,2', 'Zero,B1,D2');
    end;

    [Test]
    procedure Order_OnlyB()
    // CLAIM: two extensions of XApp B of an enum of XApp A go by id.
    begin
        Check(Enum::"FIX XA Order Only B".Ordinals(), Enum::"FIX XA Order Only B".Names(), '0,1,2', 'Zero,B1,B2');
    end;

    [Test]
    procedure Order_BLowRev()
    // CLAIM: the extension of XApp B (ordinal 1, id 54127) comes after that of XApp A (ordinal 2, id 93975), not by ordinal.
    // PREDICTED, not run yet.
    begin
        Check(Enum::"FIX XA Order B Low Rev".Ordinals(), Enum::"FIX XA Order B Low Rev".Names(), '0,2,1', 'Zero,A2,B1');
    end;

    [Test]
    procedure Order_BHighRev()
    // CLAIM: the extension of XApp B (ordinal 1, id 93987) comes after that of XApp A (ordinal 2, id 93974), not by ordinal.
    // PREDICTED, not run yet.
    begin
        Check(Enum::"FIX XA Order B High Rev".Ordinals(), Enum::"FIX XA Order B High Rev".Names(), '0,2,1', 'Zero,A2,B1');
    end;

    [Test]
    procedure Order_BAndDRev()
    // CLAIM: the extension of XApp B (ordinal 2) comes before that of XApp D (ordinal 1), not by ordinal. PREDICTED, not run yet.
    begin
        Check(Enum::"FIX XA Order B And D Rev".Ordinals(), Enum::"FIX XA Order B And D Rev".Names(), '0,2,1', 'Zero,B2,D1');
    end;

    [Test]
    procedure Order_IdOrdInA()
    // CLAIM: the three extensions of XApp A go by id (93960, 93961, 93962), not by place in the file or by ordinal.
    // PREDICTED, not run yet.
    begin
        Check(Enum::"FIX XA Order Id Ord In A".Ordinals(), Enum::"FIX XA Order Id Ord In A".Names(), '0,2,3,1', 'Zero,A2,A3,A1');
    end;

    [Test]
    procedure Order_IdOrdInB()
    // CLAIM: the three extensions of XApp B go by id (54129, 54130, 54131), not by place in the file or by ordinal.
    // PREDICTED, not run yet.
    begin
        Check(Enum::"FIX XA Order Id Ord In B".Ordinals(), Enum::"FIX XA Order Id Ord In B".Names(), '0,2,3,1', 'Zero,B2,B3,B1');
    end;
}
