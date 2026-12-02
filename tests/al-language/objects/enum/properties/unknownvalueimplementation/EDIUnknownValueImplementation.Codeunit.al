// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: EDI Greeter (interface), EDI Kind (60309), EDI Default Impl (60310),
//                EDI Own Impl (60311), EDI Unknown Impl (60312)
//
// CLAIM: an enum can name its implementing codeunit in three places -- per value with
// `Implementation`, once for the whole enum with `DefaultImplementation`, and for
// ordinals it does not declare with `UnknownValueImplementation` -- and assigning an
// enum value to an interface variable resolves them in that order.
//
// An enum that declares ONLY DefaultImplementation still casts to its interface. Base
// Application enum 205 "Alt. Cust VAT Reg. Doc." is written exactly that way and
// Codeunit 207 "Alt. Cust. VAT Reg. Orchest." casts it on every Sales Header insert.
//
// Each implementation returns a distinct string, so a resolver that always landed on
// one of them could not pass more than one of these tests.
codeunit 57001 "EDI UnknownValueImplementation"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Cleanup: Codeunit ALTFixtureCleanup;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
    end;

    [Test]
    procedure EnumInterface_UndeclaredOrdinal_UsesUnknownValueImplementation()
    var
        Kind: Enum "EDI Kind";
        Greeter: Interface "EDI Greeter";
    begin
        // [SCENARIO] Ordinal 99 is not declared by the enum, so neither of the first two
        //            steps applies and the cast must reach UnknownValueImplementation.
        Initialize();

        Kind := "EDI Kind".FromInteger(99);
        Assert.AreEqual(99, Kind.AsInteger(), 'FromInteger(99) must carry the undeclared ordinal through');

        Greeter := Kind;

        Assert.AreEqual('UNKNOWN', Greeter.Greet(),
            'an ordinal the enum does not declare must dispatch to UnknownValueImplementation');
    end;
}
