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

    local procedure See(Name: Text; Value: Text)
    begin
        Observer.Observe(Name, Value);
    end;
}
