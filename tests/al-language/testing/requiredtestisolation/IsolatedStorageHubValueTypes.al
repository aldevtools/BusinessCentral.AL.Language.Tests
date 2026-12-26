// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/isolatedstorage/isolatedstorage-set-string-string-datascope-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-requiredtestisolation-property
// Scope: in-scope
// Fixtures used: none
// Probe (AL Runner pull request 12157): which value types of IsolatedStorage.Set does a later codeunit still see after a hub
//   codeunit with RequiredTestIsolation = Disabled set them? "SVT Writer" (hub leg) sets one key per test. "SVT Reader" runs
//   later under "Test Runner - Isol. Codeunit" (130450). See HubLegOrder.al for the order of the two legs.
// Accepted value arguments (compiler): Text, Guid, Code, Label, TextConst, Char, SecretText, Variant. Integer, BigInteger,
//   Decimal, Boolean, Byte, Option, Date, Time, DateTime, Duration, DateFormula, RecordId, TextBuilder and JsonObject are
//   compile errors. A Variant that holds an Integer compiles and fails at run time.
// Measured on BC 28.5 and 29.0, local BC on Linux, as a standalone app, two equal runs each (2026-12-26). Every key that was
//   set is there in the later codeunit, with the same text. A Guid reads back as Format(Guid).
// Route: the values describe the bc-linux route (hub leg first, then 130450). The Windows nightly runs everything on one route,
//   so it can differ. BC 27 has no hub leg; not measured there.
// Object ids 88780-88781.
// BC versions: 28.5, 29.0

#if BC28PLUS

codeunit 88780 "SVT Writer"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    [Test]
    procedure Sets_VariantInteger()
    var
        X: Variant;
    begin
        X := 42;
        asserterror IsolatedStorage.Set('SVTVariantInteger', X, DataScope::Module);
    end;

    [Test]
    procedure Sets_Guid()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTGuid', G, DataScope::Module);
    end;

    [Test]
    procedure Sets_Text()
    begin
        IsolatedStorage.Set('SVTText', 'plain text', DataScope::Module);
    end;

    [Test]
    procedure Sets_Code()
    var
        C: Code[20];
    begin
        C := 'abc x';
        IsolatedStorage.Set('SVTCode', C, DataScope::Module);
    end;

    [Test]
    procedure Sets_Label()
    var
        ValueLbl: Label 'label value', Locked = true;
    begin
        IsolatedStorage.Set('SVTLabel', ValueLbl, DataScope::Module);
    end;

    [Test]
    procedure Sets_TextConst()
    var
        ValueTxt: TextConst ENU = 'textconst value';
    begin
        IsolatedStorage.Set('SVTTextConst', ValueTxt, DataScope::Module);
    end;

    [Test]
    procedure Sets_Char()
    var
        Ch: Char;
    begin
        Ch := 'Q';
        IsolatedStorage.Set('SVTChar', Ch, DataScope::Module);
    end;

    [Test]
    procedure Sets_GuidText()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTGuidText', Format(G), DataScope::Module);
    end;

    [Test]
    procedure Sets_Secret()
    var
        S: SecretText;
        V: Text;
    begin
        V := 'secret value';
        S := V;
        IsolatedStorage.Set('SVTSecret', S, DataScope::Module);
    end;

    [Test]
    procedure Sets_VariantGuid()
    var
        G: Guid;
        X: Variant;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        X := G;
        IsolatedStorage.Set('SVTVariantGuid', X, DataScope::Module);
    end;

    [Test]
    procedure Sets_VariantText()
    var
        X: Variant;
    begin
        X := 'variant text';
        IsolatedStorage.Set('SVTVariantText', X, DataScope::Module);
    end;

    [Test]
    procedure Sets_GuidThenText()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTTwice', G, DataScope::Module);
        IsolatedStorage.Set('SVTTwice', 'second', DataScope::Module);
    end;

    [Test]
    procedure Sets_GuidCompany()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTGuidCompany', G, DataScope::Company);
    end;

    [Test]
    procedure Sets_TextCompany()
    begin
        IsolatedStorage.Set('SVTTextCompany', 'plain text', DataScope::Company);
    end;

    [Test]
    procedure Sets_GuidUser()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTGuidUser', G, DataScope::User);
    end;

    [Test]
    procedure Sets_TextUser()
    begin
        IsolatedStorage.Set('SVTTextUser', 'plain text', DataScope::User);
    end;

    [Test]
    procedure Sets_GuidCompanyAndUser()
    var
        G: Guid;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        IsolatedStorage.Set('SVTGuidCompanyAndUser', G, DataScope::CompanyAndUser);
    end;

    [Test]
    procedure Sets_TextCompanyAndUser()
    begin
        IsolatedStorage.Set('SVTTextCompanyAndUser', 'plain text', DataScope::CompanyAndUser);
    end;
}

codeunit 88781 "SVT Reader"
{
    Subtype = Test;

    [Test]
    procedure Reads_VariantInteger()
    begin
        if IsolatedStorage.Contains('SVTVariantInteger', DataScope::Module) then
            Error('SVTVariantInteger is there');
    end;

    [Test]
    procedure Reads_Guid()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTGuid', DataScope::Module, Value) then
            Error('SVTGuid is gone');
        if Value <> Format(G) then
            Error('SVTGuid: got <%1>', Value);
    end;

    [Test]
    procedure Reads_Text()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTText', DataScope::Module, Value) then
            Error('SVTText is gone');
        if Value <> 'plain text' then
            Error('SVTText: got <%1>', Value);
    end;

    [Test]
    procedure Reads_Code()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTCode', DataScope::Module, Value) then
            Error('SVTCode is gone');
        if Value <> 'ABC X' then
            Error('SVTCode: got <%1>', Value);
    end;

    [Test]
    procedure Reads_Label()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTLabel', DataScope::Module, Value) then
            Error('SVTLabel is gone');
        if Value <> 'label value' then
            Error('SVTLabel: got <%1>', Value);
    end;

    [Test]
    procedure Reads_TextConst()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTTextConst', DataScope::Module, Value) then
            Error('SVTTextConst is gone');
        if Value <> 'textconst value' then
            Error('SVTTextConst: got <%1>', Value);
    end;

    [Test]
    procedure Reads_Char()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTChar', DataScope::Module, Value) then
            Error('SVTChar is gone');
        if Value <> 'Q' then
            Error('SVTChar: got <%1>', Value);
    end;

    [Test]
    procedure Reads_GuidText()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTGuidText', DataScope::Module, Value) then
            Error('SVTGuidText is gone');
        if Value <> Format(G) then
            Error('SVTGuidText: got <%1>', Value);
    end;

    [Test]
    procedure Reads_Secret()
    begin
        if not IsolatedStorage.Contains('SVTSecret', DataScope::Module) then
            Error('SVTSecret is gone');
    end;

    [Test]
    procedure Reads_VariantGuid()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTVariantGuid', DataScope::Module, Value) then
            Error('SVTVariantGuid is gone');
        if Value <> Format(G) then
            Error('SVTVariantGuid: got <%1>', Value);
    end;

    [Test]
    procedure Reads_VariantText()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTVariantText', DataScope::Module, Value) then
            Error('SVTVariantText is gone');
        if Value <> 'variant text' then
            Error('SVTVariantText: got <%1>', Value);
    end;

    [Test]
    procedure Reads_GuidThenText()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTTwice', DataScope::Module, Value) then
            Error('SVTTwice is gone');
        if Value <> 'second' then
            Error('SVTTwice: got <%1>', Value);
    end;

    [Test]
    procedure Reads_GuidCompany()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTGuidCompany', DataScope::Company, Value) then
            Error('SVTGuidCompany is gone');
        if Value <> Format(G) then
            Error('SVTGuidCompany: got <%1>', Value);
    end;

    [Test]
    procedure Reads_TextCompany()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTTextCompany', DataScope::Company, Value) then
            Error('SVTTextCompany is gone');
        if Value <> 'plain text' then
            Error('SVTTextCompany: got <%1>', Value);
    end;

    [Test]
    procedure Reads_GuidUser()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTGuidUser', DataScope::User, Value) then
            Error('SVTGuidUser is gone');
        if Value <> Format(G) then
            Error('SVTGuidUser: got <%1>', Value);
    end;

    [Test]
    procedure Reads_TextUser()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTTextUser', DataScope::User, Value) then
            Error('SVTTextUser is gone');
        if Value <> 'plain text' then
            Error('SVTTextUser: got <%1>', Value);
    end;

    [Test]
    procedure Reads_GuidCompanyAndUser()
    var
        G: Guid;
        Value: Text;
    begin
        Evaluate(G, '{AABBCCDD-1122-3344-5566-77889900AABB}');
        if not IsolatedStorage.Get('SVTGuidCompanyAndUser', DataScope::CompanyAndUser, Value) then
            Error('SVTGuidCompanyAndUser is gone');
        if Value <> Format(G) then
            Error('SVTGuidCompanyAndUser: got <%1>', Value);
    end;

    [Test]
    procedure Reads_TextCompanyAndUser()
    var
        Value: Text;
    begin
        if not IsolatedStorage.Get('SVTTextCompanyAndUser', DataScope::CompanyAndUser, Value) then
            Error('SVTTextCompanyAndUser is gone');
        if Value <> 'plain text' then
            Error('SVTTextCompanyAndUser: got <%1>', Value);
    end;

    [Test]
    procedure Reads_NeverSet()
    begin
        if IsolatedStorage.Contains('SVTNeverSet', DataScope::Module) then
            Error('SVTNeverSet is there');
    end;
}

#endif
