// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status, Probe Observer (codeunit 69160)
// BC versions: 27.5+
//
// Facts: a Variant that holds no text raises TypeConversion wherever it goes into a Text or Code. The matrix is content (28) x source
// (variable, results of functions, array element, conditional) x place (variable, field, exit, array element, arguments of a procedure, a
// TryFunction, an interface method, an event and builtins, List and Dictionary methods), and the error text per session language.
// Observed per cell: `raises`, the contents that raise the TypeConversion into NavText or NavCode in English; `gives`, the result or
// other error of every other content.
// The tests from Variant_RecordRef_IntoEveryPlace on add a RecordRef (of a record, and never opened) as a content and the texts of 53 session
// languages, for every content that is no text; Variant_EveryWindowsLanguage_TranslatedOrEnglish: which of all languages have a text of
// their own; the *_EachPlace tests: every source and place in 1031, 1053 and 2057.
// Not covered here: `+=`, `+` and `=` with a Variant and a Text do not compile (AL0175); Validate, FieldRef.Value, SetRange and Get convert
// (codeunits "LT VaT Convert Errors", "LT VarNum To Field").
codeunit 52723 "TYP VarText Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cells: Codeunit "TYP VarText Cells";
        Help: Codeunit "TYP VarText Help";
        Cleanup: Codeunit ALTFixtureCleanup;
        Items: List of [Text];
        Texts: array[2] of Text;
        Seen: Text;
        V: Variant;

    [Test]
    procedure Variant_Variable_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from variable');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from variable');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from variable');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FunctionResult_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from codeunit function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from codeunit function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from codeunit function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CodeunitFunctionResult_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from codeunit function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from interface function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from interface function result');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from interface function result');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_InterfaceFunctionResult_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from interface function result');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from array element');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from array element');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from array element');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArrayElement_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from array element');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoTextVariable()
    begin
        Initialize();
        ObserveCell('text variable from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoCodeVariable()
    begin
        Initialize();
        ObserveCell('code variable from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoTextField()
    begin
        Initialize();
        ObserveCell('text field from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoCodeField()
    begin
        Initialize();
        ObserveCell('code field from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid=error The length of the string is 38, but it must be less than or equal to 20 characters. Value: {5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}|StringLengthExceeded; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoExitText()
    begin
        Initialize();
        ObserveCell('exit text from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoExitCode()
    begin
        Initialize();
        ObserveCell('exit code from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoTextArrayElement()
    begin
        Initialize();
        ObserveCell('text array element from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoCodeArrayElement()
    begin
        Initialize();
        ObserveCell('code array element from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoArgumentText()
    begin
        Initialize();
        ObserveCell('argument text from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoArgumentCode()
    begin
        Initialize();
        ObserveCell('argument code from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoTryArgumentText()
    begin
        Initialize();
        ObserveCell('try argument text from conditional');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=abc (try succeeded); code=C1 (try succeeded); label=a label (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoTryArgumentCode()
    begin
        Initialize();
        ObserveCell('try argument code from conditional');
        Observer.Expect('raises', '');
        Observer.Expect('gives', 'integer=try failed: TypeConversion; biginteger=try failed: TypeConversion; decimal=try failed: TypeConversion; true=try failed: TypeConversion; false=try failed: TypeConversion; date=try failed: TypeConversion; blank date=try failed: TypeConversion; closing date=try failed: TypeConversion; time=try failed: TypeConversion; blank time=try failed: TypeConversion; datetime=try failed: TypeConversion; blank datetime=try failed: TypeConversion; duration=try failed: TypeConversion; zero duration=try failed: TypeConversion; option=try failed: TypeConversion; option field=try failed: TypeConversion; enum=try failed: TypeConversion; transaction type=try failed: TypeConversion; record id=try failed: TypeConversion; record=try failed: TypeConversion; text=ABC (try succeeded); code=C1 (try succeeded); label=A LABEL (try succeeded); char=A (try succeeded); byte=A (try succeeded); guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B} (try succeeded); date formula=1D (try succeeded); unassigned= (try succeeded); ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoInterfaceArgumentText()
    begin
        Initialize();
        ObserveCell('interface argument text from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoInterfaceArgumentCode()
    begin
        Initialize();
        ObserveCell('interface argument code from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoEventArgumentText()
    begin
        Initialize();
        ObserveCell('event argument text from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoEventArgumentCode()
    begin
        Initialize();
        ObserveCell('event argument code from conditional');
        Observer.Expect('raises', 'integer NavCode; biginteger NavCode; decimal NavCode; true NavCode; false NavCode; date NavCode; blank date NavCode; closing date NavCode; time NavCode; blank time NavCode; datetime NavCode; blank datetime NavCode; duration NavCode; zero duration NavCode; option NavCode; option field NavCode; enum NavCode; transaction type NavCode; record id NavCode; record NavCode; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoListAdd()
    begin
        Initialize();
        ObserveCell('list add from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Conditional_IntoDictionaryKey()
    begin
        Initialize();
        ObserveCell('dictionary key from conditional');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoEventArgumentWithoutSubscriber()
    begin
        Initialize();
        ObserveCell('event argument without subscriber from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=returned; code=returned; label=returned; char=returned; byte=returned; guid=returned; date formula=returned; unassigned=returned; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListSet()
    begin
        Initialize();
        ObserveCell('list set from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListInsert()
    begin
        Initialize();
        ObserveCell('list insert from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListContains()
    begin
        Initialize();
        ObserveCell('list contains from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=Yes; code=No; label=No; char=No; byte=No; guid=No; date formula=No; unassigned=No; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListIndexOf()
    begin
        Initialize();
        ObserveCell('list index of from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=1; code=0; label=0; char=0; byte=0; guid=0; date formula=0; unassigned=0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoListRemove()
    begin
        Initialize();
        ObserveCell('list remove from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=Yes; code=No; label=No; char=No; byte=No; guid=No; date formula=No; unassigned=No; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoDictionaryValue()
    begin
        Initialize();
        ObserveCell('dictionary value from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoDictionarySet()
    begin
        Initialize();
        ObserveCell('dictionary set from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoDictionaryContainsKey()
    begin
        Initialize();
        ObserveCell('dictionary contains key from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=Yes; code=No; label=No; char=No; byte=No; guid=No; date formula=No; unassigned=No; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoTextBuilderAppend()
    begin
        Initialize();
        ObserveCell('text builder append from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=abc; code=C1; label=a label; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoStrlen()
    begin
        Initialize();
        ObserveCell('strlen from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=3; code=2; label=7; char=1; byte=1; guid=38; date formula=2; unassigned=0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoUppercase()
    begin
        Initialize();
        ObserveCell('uppercase from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=ABC; code=C1; label=A LABEL; char=A; byte=A; guid={5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoCopystr()
    begin
        Initialize();
        ObserveCell('copystr from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=ab; code=C1; label=a ; char=A; byte=A; guid={5; date formula=1D; unassigned=; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_Variable_IntoStrpos()
    begin
        Initialize();
        ObserveCell('strpos from variable');
        Observer.Expect('raises', 'integer NavText; biginteger NavText; decimal NavText; true NavText; false NavText; date NavText; blank date NavText; closing date NavText; time NavText; blank time NavText; datetime NavText; blank datetime NavText; duration NavText; zero duration NavText; option NavText; option field NavText; enum NavText; transaction type NavText; record id NavText; record NavText; ');
        Observer.Expect('gives', 'text=2; code=0; label=5; char=0; byte=0; guid=0; date formula=0; unassigned=0; ');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_GermanSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(1031);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_SwissGermanSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(2055);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_AustrianGermanSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(3079);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FrenchSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(1036);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_DanishSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(1030);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_DutchSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(1043);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavText-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavCode-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_BritishSession_ErrorText()
    begin
        Initialize();
        GlobalLanguage(2057);
        ObserveTexts('NavText', 'text variable,text field,exit text,text array element,argument text,interface argument text,event argument text,list add,dictionary key,strlen,list set,dictionary value,text builder append');
        ObserveTexts('NavCode', 'code variable,code field,exit code,code array element,argument code,interface argument code,event argument code');
        GlobalLanguage(1033);
        Observer.Expect('NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('NavText differs', '');
        Observer.Expect('NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_IntoList_RaisedAdd_LeavesTheList()
    begin
        Initialize();
        Items.Add('x');
        V := true;
        asserterror Items.Add(V);
        See('count', Format(Items.Count()));
        Observer.Expect('count', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_IntoArrayElement_Raised_KeepsTheElement()
    begin
        Initialize();
        Texts[2] := 'before';
        V := true;
        asserterror Texts[2] := V;
        See('element', Texts[2]);
        Observer.Expect('element', 'before');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_IntoEventArgument_Raised_SubscriberDoesNotRun()
    begin
        Initialize();
        Seen := 'not heard';
        V := true;
        asserterror Help.OnText(V, Seen);
        See('seen', Seen);
        Observer.Expect('seen', 'not heard');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_RecordRef_IntoEveryPlace()
    begin
        Initialize();
        ObserveContent('record ref');
        Observer.Expect('raises', '68 NavText, 42 NavCode, 12 inside the try');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ClosedRecordRef_IntoEveryPlace()
    begin
        Initialize();
        ObserveContent('closed record ref');
        Observer.Expect('raises', '68 NavText, 42 NavCode, 12 inside the try');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_AustralianToIrishSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('3081,4105,5129,6153');
        Observer.Expect('3081 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('3081 NavText differs', '');
        Observer.Expect('3081 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('3081 NavCode differs', '');
        Observer.Expect('4105 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('4105 NavText differs', '');
        Observer.Expect('4105 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('4105 NavCode differs', '');
        Observer.Expect('5129 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('5129 NavText differs', '');
        Observer.Expect('5129 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('5129 NavCode differs', '');
        Observer.Expect('6153 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('6153 NavText differs', '');
        Observer.Expect('6153 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('6153 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_OtherEnglishSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('7177,16393');
        Observer.Expect('7177 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('7177 NavText differs', '');
        Observer.Expect('7177 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('7177 NavCode differs', '');
        Observer.Expect('16393 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('16393 NavText differs', '');
        Observer.Expect('16393 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('16393 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_GermanSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1031,2055,3079');
        Observer.Expect('1031 NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('1031 NavText differs', '');
        Observer.Expect('1031 NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('1031 NavCode differs', '');
        Observer.Expect('2055 NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('2055 NavText differs', '');
        Observer.Expect('2055 NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('2055 NavCode differs', '');
        Observer.Expect('3079 NavText', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('3079 NavText differs', '');
        Observer.Expect('3079 NavCode', 'Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion');
        Observer.Expect('3079 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_FrenchSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1036,2060,3084,4108');
        Observer.Expect('1036 NavText', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1036 NavText differs', '');
        Observer.Expect('1036 NavCode', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1036 NavCode differs', '');
        Observer.Expect('2060 NavText', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('2060 NavText differs', '');
        Observer.Expect('2060 NavCode', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('2060 NavCode differs', '');
        Observer.Expect('3084 NavText', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('3084 NavText differs', '');
        Observer.Expect('3084 NavCode', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('3084 NavCode differs', '');
        Observer.Expect('4108 NavText', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('4108 NavText differs', '');
        Observer.Expect('4108 NavCode', 'L''expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne peut pas être convertie vers une valeur de type Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('4108 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_DutchAndDanishSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1043,2067,1030');
        Observer.Expect('1043 NavText', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavText-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('1043 NavText differs', '');
        Observer.Expect('1043 NavCode', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavCode-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('1043 NavCode differs', '');
        Observer.Expect('2067 NavText', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavText-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('2067 NavText differs', '');
        Observer.Expect('2067 NavCode', 'Typeconversie van de expressie Microsoft.Dynamics.Nav.Runtime.NavIndirectValue naar een Microsoft.Dynamics.Nav.Runtime.NavCode-waarde is niet mogelijk.|TypeConversion');
        Observer.Expect('2067 NavCode differs', '');
        Observer.Expect('1030 NavText', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-værdi.|TypeConversion');
        Observer.Expect('1030 NavText differs', '');
        Observer.Expect('1030 NavCode', 'Udtrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-værdi.|TypeConversion');
        Observer.Expect('1030 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_NordicSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1053,1044,1035,1039');
        Observer.Expect('1053 NavText', 'Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion');
        Observer.Expect('1053 NavText differs', '');
        Observer.Expect('1053 NavCode', 'Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion');
        Observer.Expect('1053 NavCode differs', '');
        Observer.Expect('1044 NavText', 'Uttrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavText-verdi.|TypeConversion');
        Observer.Expect('1044 NavText differs', '');
        Observer.Expect('1044 NavCode', 'Uttrykket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan ikke typekonverteres til en Microsoft.Dynamics.Nav.Runtime.NavCode-verdi.|TypeConversion');
        Observer.Expect('1044 NavCode differs', '');
        Observer.Expect('1035 NavText', 'Lausekkeen Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tyyppiä ei voi muuntaa arvoksi Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1035 NavText differs', '');
        Observer.Expect('1035 NavCode', 'Lausekkeen Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tyyppiä ei voi muuntaa arvoksi Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1035 NavCode differs', '');
        Observer.Expect('1039 NavText', 'Ekki má merkjaskipta segðinni Microsoft.Dynamics.Nav.Runtime.NavIndirectValue í gildið Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1039 NavText differs', '');
        Observer.Expect('1039 NavCode', 'Ekki má merkjaskipta segðinni Microsoft.Dynamics.Nav.Runtime.NavIndirectValue í gildið Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1039 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ItalianAndSpanishSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1040,2064,3082,2058');
        Observer.Expect('1040 NavText', 'Non è possibile convertire il tipo dell''espressione Microsoft.Dynamics.Nav.Runtime.NavIndirectValue in un valore Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1040 NavText differs', '');
        Observer.Expect('1040 NavCode', 'Non è possibile convertire il tipo dell''espressione Microsoft.Dynamics.Nav.Runtime.NavIndirectValue in un valore Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1040 NavCode differs', '');
        Observer.Expect('2064 NavText', 'Non è possibile convertire il tipo dell''espressione Microsoft.Dynamics.Nav.Runtime.NavIndirectValue in un valore Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('2064 NavText differs', '');
        Observer.Expect('2064 NavCode', 'Non è possibile convertire il tipo dell''espressione Microsoft.Dynamics.Nav.Runtime.NavIndirectValue in un valore Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('2064 NavCode differs', '');
        Observer.Expect('3082 NavText', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('3082 NavText differs', '');
        Observer.Expect('3082 NavCode', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('3082 NavCode differs', '');
        Observer.Expect('2058 NavText', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('2058 NavText differs', '');
        Observer.Expect('2058 NavCode', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('2058 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_SlavicSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1029,1045,1049');
        Observer.Expect('1029 NavText', 'Výraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nemůže být konvertován na hodnotu Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1029 NavText differs', '');
        Observer.Expect('1029 NavCode', 'Výraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nemůže být konvertován na hodnotu Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1029 NavCode differs', '');
        Observer.Expect('1045 NavText', 'Nie można przekonwertować wyrażenia Microsoft.Dynamics.Nav.Runtime.NavIndirectValue na wartość typu Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1045 NavText differs', '');
        Observer.Expect('1045 NavCode', 'Nie można przekonwertować wyrażenia Microsoft.Dynamics.Nav.Runtime.NavIndirectValue na wartość typu Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1045 NavCode differs', '');
        Observer.Expect('1049 NavText', 'Выражение Microsoft.Dynamics.Nav.Runtime.NavIndirectValue нельзя преобразовать по типу к значению Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1049 NavText differs', '');
        Observer.Expect('1049 NavCode', 'Выражение Microsoft.Dynamics.Nav.Runtime.NavIndirectValue нельзя преобразовать по типу к значению Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1049 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_PortugueseSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1046,2070');
        Observer.Expect('1046 NavText', 'Não é possível converter o tipo de expressão Microsoft.Dynamics.Nav.Runtime.NavIndirectValue em um valor Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1046 NavText differs', '');
        Observer.Expect('1046 NavCode', 'Não é possível converter o tipo de expressão Microsoft.Dynamics.Nav.Runtime.NavIndirectValue em um valor Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1046 NavCode differs', '');
        Observer.Expect('2070 NavText', 'Não é possível converter o tipo da expressão Microsoft.Dynamics.Nav.Runtime.NavIndirectValue num valor de Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('2070 NavText differs', '');
        Observer.Expect('2070 NavCode', 'Não é possível converter o tipo da expressão Microsoft.Dynamics.Nav.Runtime.NavIndirectValue num valor de Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('2070 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_HungarianTurkishJapaneseSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1038,1055,1041');
        Observer.Expect('1038 NavText', 'A(z) Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kifejezés típusa nem konvertálható Microsoft.Dynamics.Nav.Runtime.NavText értékké.|TypeConversion');
        Observer.Expect('1038 NavText differs', '');
        Observer.Expect('1038 NavCode', 'A(z) Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kifejezés típusa nem konvertálható Microsoft.Dynamics.Nav.Runtime.NavCode értékké.|TypeConversion');
        Observer.Expect('1038 NavCode differs', '');
        Observer.Expect('1055 NavText', 'Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ifadesi tür dönüşümü Microsoft.Dynamics.Nav.Runtime.NavText değerine yapılamaz.|TypeConversion');
        Observer.Expect('1055 NavText differs', '');
        Observer.Expect('1055 NavCode', 'Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ifadesi tür dönüşümü Microsoft.Dynamics.Nav.Runtime.NavCode değerine yapılamaz.|TypeConversion');
        Observer.Expect('1055 NavCode differs', '');
        Observer.Expect('1041 NavText', '式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue は Microsoft.Dynamics.Nav.Runtime.NavText の値に型変換できません。|TypeConversion');
        Observer.Expect('1041 NavText differs', '');
        Observer.Expect('1041 NavCode', '式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue は Microsoft.Dynamics.Nav.Runtime.NavCode の値に型変換できません。|TypeConversion');
        Observer.Expect('1041 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ChineseSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1028,3076,2052');
        Observer.Expect('1028 NavText', '運算式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 無法進行型別轉換成為 Microsoft.Dynamics.Nav.Runtime.NavText 值。|TypeConversion');
        Observer.Expect('1028 NavText differs', '');
        Observer.Expect('1028 NavCode', '運算式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 無法進行型別轉換成為 Microsoft.Dynamics.Nav.Runtime.NavCode 值。|TypeConversion');
        Observer.Expect('1028 NavCode differs', '');
        Observer.Expect('3076 NavText', '運算式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 無法進行型別轉換成為 Microsoft.Dynamics.Nav.Runtime.NavText 值。|TypeConversion');
        Observer.Expect('3076 NavText differs', '');
        Observer.Expect('3076 NavCode', '運算式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 無法進行型別轉換成為 Microsoft.Dynamics.Nav.Runtime.NavCode 值。|TypeConversion');
        Observer.Expect('3076 NavCode differs', '');
        Observer.Expect('2052 NavText', '无法将表达式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 的类型转换为 Microsoft.Dynamics.Nav.Runtime.NavText 值。|TypeConversion');
        Observer.Expect('2052 NavText differs', '');
        Observer.Expect('2052 NavCode', '无法将表达式 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue 的类型转换为 Microsoft.Dynamics.Nav.Runtime.NavCode 值。|TypeConversion');
        Observer.Expect('2052 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_KoreanThaiVietnameseSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1042,1054,1066');
        Observer.Expect('1042 NavText', '식 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue을(를) Microsoft.Dynamics.Nav.Runtime.NavText 값으로 유형 변환 할 수 없습니다.|TypeConversion');
        Observer.Expect('1042 NavText differs', '');
        Observer.Expect('1042 NavCode', '식 Microsoft.Dynamics.Nav.Runtime.NavIndirectValue을(를) Microsoft.Dynamics.Nav.Runtime.NavCode 값으로 유형 변환 할 수 없습니다.|TypeConversion');
        Observer.Expect('1042 NavCode differs', '');
        Observer.Expect('1054 NavText', 'นิพจน์ Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ไม่สามารถแปลงชนิดข้อมูลเป็นค่า Microsoft.Dynamics.Nav.Runtime.NavText|TypeConversion');
        Observer.Expect('1054 NavText differs', '');
        Observer.Expect('1054 NavCode', 'นิพจน์ Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ไม่สามารถแปลงชนิดข้อมูลเป็นค่า Microsoft.Dynamics.Nav.Runtime.NavCode|TypeConversion');
        Observer.Expect('1054 NavCode differs', '');
        Observer.Expect('1066 NavText', 'Không thể chuyển đổi loại biểu thức Microsoft.Dynamics.Nav.Runtime.NavIndirectValue sang một giá trị Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1066 NavText differs', '');
        Observer.Expect('1066 NavCode', 'Không thể chuyển đổi loại biểu thức Microsoft.Dynamics.Nav.Runtime.NavIndirectValue sang một giá trị Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1066 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_BulgarianGreekUkrainianSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1026,1032,1058');
        Observer.Expect('1026 NavText', 'Типът на израза Microsoft.Dynamics.Nav.Runtime.NavIndirectValue не може да се преобразува в стойност Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1026 NavText differs', '');
        Observer.Expect('1026 NavCode', 'Типът на израза Microsoft.Dynamics.Nav.Runtime.NavIndirectValue не може да се преобразува в стойност Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1026 NavCode differs', '');
        Observer.Expect('1032 NavText', 'Η έκφραση Microsoft.Dynamics.Nav.Runtime.NavIndirectValue δεν μπορεί να μετατραπεί σε τύπο σε τιμή Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1032 NavText differs', '');
        Observer.Expect('1032 NavCode', 'Η έκφραση Microsoft.Dynamics.Nav.Runtime.NavIndirectValue δεν μπορεί να μετατραπεί σε τύπο σε τιμή Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1032 NavCode differs', '');
        Observer.Expect('1058 NavText', 'Вираз "Microsoft.Dynamics.Nav.Runtime.NavIndirectValue" не можна перетворити на тип зі значенням "Microsoft.Dynamics.Nav.Runtime.NavText".|TypeConversion');
        Observer.Expect('1058 NavText differs', '');
        Observer.Expect('1058 NavCode', 'Вираз "Microsoft.Dynamics.Nav.Runtime.NavIndirectValue" не можна перетворити на тип зі значенням "Microsoft.Dynamics.Nav.Runtime.NavCode".|TypeConversion');
        Observer.Expect('1058 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_CroatianSlovakSlovenianSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1050,9242,1051,1060');
        Observer.Expect('1050 NavText', 'Izraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne može se po vrsti pretvoriti u vrijednost Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1050 NavText differs', '');
        Observer.Expect('1050 NavCode', 'Izraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne može se po vrsti pretvoriti u vrijednost Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1050 NavCode differs', '');
        Observer.Expect('9242 NavText', 'Izraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne može da konvertuje tip u vrednost Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('9242 NavText differs', '');
        Observer.Expect('9242 NavCode', 'Izraz Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ne može da konvertuje tip u vrednost Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('9242 NavCode differs', '');
        Observer.Expect('1051 NavText', 'Typ výrazu Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nemôže byť skonvertovaný na hodnotu Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1051 NavText differs', '');
        Observer.Expect('1051 NavCode', 'Typ výrazu Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nemôže byť skonvertovaný na hodnotu Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1051 NavCode differs', '');
        Observer.Expect('1060 NavText', 'Vrste izraza Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ni mogoče pretvoriti v vrednost Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1060 NavText differs', '');
        Observer.Expect('1060 NavCode', 'Vrste izraza Microsoft.Dynamics.Nav.Runtime.NavIndirectValue ni mogoče pretvoriti v vrednost Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1060 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_BalticSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1061,1062,1063');
        Observer.Expect('1061 NavText', 'Avaldise Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tüüp ei saa olla teisendatud väärtusele Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1061 NavText differs', '');
        Observer.Expect('1061 NavCode', 'Avaldise Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tüüp ei saa olla teisendatud väärtusele Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1061 NavCode differs', '');
        Observer.Expect('1062 NavText', 'Izteiksmes Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tipu nevar pārveidot par Microsoft.Dynamics.Nav.Runtime.NavText vērtību.|TypeConversion');
        Observer.Expect('1062 NavText differs', '');
        Observer.Expect('1062 NavCode', 'Izteiksmes Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tipu nevar pārveidot par Microsoft.Dynamics.Nav.Runtime.NavCode vērtību.|TypeConversion');
        Observer.Expect('1062 NavCode differs', '');
        Observer.Expect('1063 NavText', 'Išraiškos Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tipas negali būti konvertuotas į reikšmę Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1063 NavText differs', '');
        Observer.Expect('1063 NavCode', 'Išraiškos Microsoft.Dynamics.Nav.Runtime.NavIndirectValue tipas negali būti konvertuotas į reikšmę Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1063 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_RomanianAndTraditionalSpanishSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1048,1034');
        Observer.Expect('1048 NavText', 'Expresia Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nu poate suporta conversia tip la o valoare Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1048 NavText differs', '');
        Observer.Expect('1048 NavCode', 'Expresia Microsoft.Dynamics.Nav.Runtime.NavIndirectValue nu poate suporta conversia tip la o valoare Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1048 NavCode differs', '');
        Observer.Expect('1034 NavText', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavText.|TypeConversion');
        Observer.Expect('1034 NavText differs', '');
        Observer.Expect('1034 NavCode', 'El tipo de la expresión Microsoft.Dynamics.Nav.Runtime.NavIndirectValue no puede convertirse a un valor Microsoft.Dynamics.Nav.Runtime.NavCode.|TypeConversion');
        Observer.Expect('1034 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_ArabicHebrewSerbianSessions_ErrorText_EachContent()
    begin
        Initialize();
        ObserveLanguages('1025,1037,2074');
        Observer.Expect('1025 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('1025 NavText differs', '');
        Observer.Expect('1025 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('1025 NavCode differs', '');
        Observer.Expect('1037 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('1037 NavText differs', '');
        Observer.Expect('1037 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('1037 NavCode differs', '');
        Observer.Expect('2074 NavText', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion');
        Observer.Expect('2074 NavText differs', '');
        Observer.Expect('2074 NavCode', 'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion');
        Observer.Expect('2074 NavCode differs', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_EveryWindowsLanguage_TranslatedOrEnglish()
    begin
        Initialize();
        ObserveEveryLanguage();
        Observer.Expect('translated', '1026 1028 1029 1030 1031 1032 1034 1035 1036 1038 1039 1040 1041 1042 1043 1044 1045 1046 1048 1049 1050 1051 1053 1054 1055 1058 1060 1061 1062 1063 1066 2052 2055 2058 2060 2064 2067 2070 3076 3079 3082 3084 4108 9242 ');
        Observer.Expect('more than 100 languages with the English text', 'true');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_GermanSession_ErrorText_VariableAndFunctionResults_EachPlace()
    begin
        Initialize();
        ObserveSources(1031, 'variable,function result,codeunit function result');
        Observer.Expect('variable: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '506');
        Observer.Expect('variable: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('variable: try failed: TypeConversion', '44');
        Observer.Expect('function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '198');
        Observer.Expect('function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('function result: try failed: TypeConversion', '44');
        Observer.Expect('codeunit function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '198');
        Observer.Expect('codeunit function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('codeunit function result: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_GermanSession_ErrorText_InterfaceArrayAndConditional_EachPlace()
    begin
        Initialize();
        ObserveSources(1031, 'interface function result,array element,conditional');
        Observer.Expect('interface function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '198');
        Observer.Expect('interface function result: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('interface function result: try failed: TypeConversion', '44');
        Observer.Expect('array element: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '198');
        Observer.Expect('array element: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('array element: try failed: TypeConversion', '44');
        Observer.Expect('conditional: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavText-Wert typkonvertiert werden.|TypeConversion', '198');
        Observer.Expect('conditional: Der Ausdruck Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kann nicht in einen Microsoft.Dynamics.Nav.Runtime.NavCode-Wert typkonvertiert werden.|TypeConversion', '154');
        Observer.Expect('conditional: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_SwedishSession_ErrorText_VariableAndFunctionResults_EachPlace()
    begin
        Initialize();
        ObserveSources(1053, 'variable,function result,codeunit function result');
        Observer.Expect('variable: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '506');
        Observer.Expect('variable: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('variable: try failed: TypeConversion', '44');
        Observer.Expect('function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '198');
        Observer.Expect('function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('function result: try failed: TypeConversion', '44');
        Observer.Expect('codeunit function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '198');
        Observer.Expect('codeunit function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('codeunit function result: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_SwedishSession_ErrorText_InterfaceArrayAndConditional_EachPlace()
    begin
        Initialize();
        ObserveSources(1053, 'interface function result,array element,conditional');
        Observer.Expect('interface function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '198');
        Observer.Expect('interface function result: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('interface function result: try failed: TypeConversion', '44');
        Observer.Expect('array element: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '198');
        Observer.Expect('array element: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('array element: try failed: TypeConversion', '44');
        Observer.Expect('conditional: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavText-värde.|TypeConversion', '198');
        Observer.Expect('conditional: Uttrycket Microsoft.Dynamics.Nav.Runtime.NavIndirectValue kan inte typkonverteras till ett Microsoft.Dynamics.Nav.Runtime.NavCode-värde.|TypeConversion', '154');
        Observer.Expect('conditional: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_BritishSession_ErrorText_VariableAndFunctionResults_EachPlace()
    begin
        Initialize();
        ObserveSources(2057, 'variable,function result,codeunit function result');
        Observer.Expect('variable: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '506');
        Observer.Expect('variable: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('variable: try failed: TypeConversion', '44');
        Observer.Expect('function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '198');
        Observer.Expect('function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('function result: try failed: TypeConversion', '44');
        Observer.Expect('codeunit function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '198');
        Observer.Expect('codeunit function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('codeunit function result: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    [Test]
    procedure Variant_BritishSession_ErrorText_InterfaceArrayAndConditional_EachPlace()
    begin
        Initialize();
        ObserveSources(2057, 'interface function result,array element,conditional');
        Observer.Expect('interface function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '198');
        Observer.Expect('interface function result: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('interface function result: try failed: TypeConversion', '44');
        Observer.Expect('array element: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '198');
        Observer.Expect('array element: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('array element: try failed: TypeConversion', '44');
        Observer.Expect('conditional: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion', '198');
        Observer.Expect('conditional: The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion', '154');
        Observer.Expect('conditional: try failed: TypeConversion', '44');
        Observer.Expect('others', '');
        Observer.Verify();
    end;

    local procedure Initialize()
    begin
        Cleanup.Initialize();
        GlobalLanguage(1033);
        Clear(Items);
        Clear(Texts);
        Clear(V);
    end;

    local procedure ObserveCell(Cell: Text)
    var
        Content: Text;
        Result: Text;
        Raises: TextBuilder;
        Gives: TextBuilder;
    begin
        foreach Content in Cells.ContentNames() do
            if Cells.Run(Cell, Content, Result) then
                Gives.Append(Content + '=' + Result + '; ')
            else
                case GetLastErrorText() + '|' + GetLastErrorCode() of
                    'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion':
                        Raises.Append(Content + ' NavText; ');
                    'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion':
                        Raises.Append(Content + ' NavCode; ');
                    else
                        Gives.Append(Content + '=error ' + GetLastErrorText() + '|' + GetLastErrorCode() + '; ');
                end;
        See('raises', Raises.ToText());
        See('gives', Gives.ToText());
    end;

    // The error text in the session language: of the first content into the first place, and every content and place that gives another one.
    local procedure ObserveTexts(Target: Text; Places: Text)
    var
        Content: Text;
        First: Text;
        Differs: Text;
        Place: Text;
        Raised: Text;
        Result: Text;
    begin
        foreach Place in Places.Split(',') do
            foreach Content in Cells.RaisingNames() do begin
                Raised := 'no error';
                if not Cells.Run(Place + ' from variable', Content, Result) then
                    Raised := GetLastErrorText() + '|' + GetLastErrorCode();
                if First = '' then
                    First := Raised;
                if Raised <> First then
                    Differs += Place + ', ' + Content + ': ' + Raised + '; ';
            end;
        See(Target, First);
        See(Target + ' differs', Differs);
    end;

    // One content into every cell: how many raise the TypeConversion into NavText and NavCode in English, how many fail inside the TryFunction, and
    // every other result.
    local procedure ObserveContent(Content: Text)
    var
        Cell: Text;
        Result: Text;
        IntoText: Integer;
        IntoCode: Integer;
        InsideTry: Integer;
        Others: TextBuilder;
    begin
        foreach Cell in Cells.CellNames() do
            if Cells.Run(Cell, Content, Result) then
                if Cell.StartsWith('try argument') and (Result = 'try failed: TypeConversion') then
                    InsideTry += 1
                else
                    Others.Append(Cell + '=' + Result + '; ')
            else
                case GetLastErrorText() + '|' + GetLastErrorCode() of
                    'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavText value.|TypeConversion':
                        IntoText += 1;
                    'The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.NavCode value.|TypeConversion':
                        IntoCode += 1;
                    else
                        Others.Append(Cell + '=error ' + GetLastErrorText() + '|' + GetLastErrorCode() + '; ');
                end;
        See('raises', StrSubstNo('%1 NavText, %2 NavCode, %3 inside the try', IntoText, IntoCode, InsideTry));
        See('others', Others.ToText());
    end;

    // Per session language the error text into a Text and into a Code, and every content and place that gives another one.
    local procedure ObserveLanguages(Languages: Text)
    var
        Language: Text;
        LanguageId: Integer;
    begin
        foreach Language in Languages.Split(',') do begin
            Evaluate(LanguageId, Language);
            ObserveLanguage(LanguageId, 'NavText', 'text variable,text field,exit text,argument text,event argument text,list add');
            ObserveLanguage(LanguageId, 'NavCode', 'code variable,code field,exit code,argument code,event argument code');
        end;
    end;

    local procedure ObserveLanguage(LanguageId: Integer; Target: Text; Places: Text)
    var
        Contents: List of [Text];
        Content: Text;
        First: Text;
        Differs: Text;
        Place: Text;
        Raised: Text;
        Result: Text;
    begin
        Contents := Cells.RaisingNames();
        Contents.Add('record ref');
        Contents.Add('closed record ref');
        GlobalLanguage(LanguageId);
        foreach Place in Places.Split(',') do
            foreach Content in Contents do begin
                Raised := 'no error';
                if not Cells.Run(Place + ' from variable', Content, Result) then
                    Raised := GetLastErrorText() + '|' + GetLastErrorCode();
                if First = '' then
                    First := Raised;
                if Raised <> First then
                    Differs += Place + ', ' + Content + ': ' + Raised + '; ';
            end;
        GlobalLanguage(1033);
        See(Format(LanguageId) + ' ' + Target, First);
        See(Format(LanguageId) + ' ' + Target + ' differs', Differs);
    end;

    // Every language of the virtual table Windows Language: the ones whose text is not the English one, for an Integer into a Text and into a Code.
    local procedure ObserveEveryLanguage()
    var
        WindowsLanguage: Record "Windows Language";
        Translated: TextBuilder;
        English: Integer;
    begin
        WindowsLanguage.FindSet();
        repeat
            GlobalLanguage(WindowsLanguage."Language ID");
            if RaisesEnglish('text variable', 'NavText') and RaisesEnglish('code variable', 'NavCode') then
                English += 1
            else
                Translated.Append(Format(WindowsLanguage."Language ID", 0, 9) + ' ');
        until WindowsLanguage.Next() = 0;
        GlobalLanguage(1033);
        See('translated', Translated.ToText());
        See('more than 100 languages with the English text', Format(English > 100, 0, 9));
    end;

    local procedure RaisesEnglish(Place: Text; Target: Text): Boolean
    var
        Result: Text;
    begin
        if Cells.Run(Place + ' from variable', 'integer', Result) then
            exit(false);
        exit(GetLastErrorText() = StrSubstNo('The expression Microsoft.Dynamics.Nav.Runtime.NavIndirectValue cannot be type-converted to a Microsoft.Dynamics.Nav.Runtime.%1 value.', Target));
    end;

    // One session language, every content into every cell: per source of the Variant the error text into a Text and into a Code with the
    // number of times it is raised, how many fail inside the TryFunction, and every other result.
    local procedure ObserveSources(LanguageId: Integer; Sources: Text)
    var
        Contents: List of [Text];
        Cell: Text;
        Content: Text;
        Kind: Text;
        Raised: Text;
        Result: Text;
        Source: Text;
        Counts: Dictionary of [Text, Integer];
        Others: TextBuilder;
    begin
        Contents := Cells.RaisingNames();
        Contents.Add('record ref');
        Contents.Add('closed record ref');
        GlobalLanguage(LanguageId);
        foreach Cell in Cells.CellNames() do begin
            Source := Cell.Substring(Cell.IndexOf(' from ') + 6);
            if Sources.Split(',').Contains(Source) then
                foreach Content in Contents do begin
                    if Cells.Run(Cell, Content, Result) then
                        Raised := Result
                    else
                        Raised := GetLastErrorText() + '|' + GetLastErrorCode();
                    Kind := Source + ': ' + Raised;
                    if Raised.EndsWith('TypeConversion') then begin
                        if not Counts.ContainsKey(Kind) then
                            Counts.Add(Kind, 0);
                        Counts.Set(Kind, Counts.Get(Kind) + 1);
                    end else
                        Others.Append(Cell + ', ' + Content + '=' + Raised + '; ');
                end;
        end;
        GlobalLanguage(1033);
        foreach Kind in Counts.Keys() do
            See(Kind, Format(Counts.Get(Kind), 0, 9));
        See('others', Others.ToText());
    end;

    local procedure See(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;
}
