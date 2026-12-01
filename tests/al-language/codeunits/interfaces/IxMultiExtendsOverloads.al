// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-interfaces-in-al
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained objects 93564-93579, test codeunit 93591
// Facts: al-runner issue 9865, second round: overloads of one member name in an interface family that compile.
//   Same name with zero and with one parameter in two bases; Code[10] and Text parameter;
//   the same member declared in two different bases of the two direct bases; two bases of the bases with the same name and other
//   parameter types; a derived interface that adds an overload of a member of its base (other parameter type, other count).
//   Which overload a call picks, through the derived interface and through each base. The shapes that do not compile are
//   must-not-compile cases 3896 and later.
// Probe: values measured on BC 27.5, 28.5 and 29.0, first in a standalone app, then in this app.
// BC versions: 27, 28, 29
interface "LT IX ICnt0"
{
    procedure First(): Text;
}

interface "LT IX ICnt1"
{
    procedure First(A: Integer): Text;
}

interface "LT IX ICnt" extends "LT IX ICnt0", "LT IX ICnt1"
{
}

codeunit 93564 "LT IX Impl Cnt" implements "LT IX ICnt"
{
    procedure First(): Text
    begin
        exit('zero');
    end;

    procedure First(A: Integer): Text
    begin
        exit('one ' + Format(A));
    end;
}

interface "LT IX ICodeA"
{
    procedure First(A: Code[10]): Text;
}

interface "LT IX ICodeB"
{
    procedure First(A: Text): Text;
}

interface "LT IX ICode" extends "LT IX ICodeA", "LT IX ICodeB"
{
}

codeunit 93566 "LT IX Impl Code" implements "LT IX ICode"
{
    procedure First(A: Code[10]): Text
    begin
        exit('code ' + A);
    end;

    procedure First(A: Text): Text
    begin
        exit('text ' + A);
    end;
}

interface "LT IX ITrA"
{
    procedure First(): Text;
}

interface "LT IX ITrD"
{
    procedure First(): Text;
}

interface "LT IX ITrB" extends "LT IX ITrA"
{
}

interface "LT IX ITrC" extends "LT IX ITrD"
{
}

interface "LT IX ITrX" extends "LT IX ITrB", "LT IX ITrC"
{
}

codeunit 93567 "LT IX Impl Trans" implements "LT IX ITrX"
{
    procedure First(): Text
    begin
        exit('trans');
    end;
}

interface "LT IX ITpA"
{
    procedure First(A: Integer): Text;
}

interface "LT IX ITpB" extends "LT IX ITpA"
{
}

interface "LT IX ITpC"
{
    procedure First(A: Text): Text;
}

interface "LT IX ITpX" extends "LT IX ITpB", "LT IX ITpC"
{
}

codeunit 93568 "LT IX Impl TransParam" implements "LT IX ITpX"
{
    procedure First(A: Integer): Text
    begin
        exit('int ' + Format(A));
    end;

    procedure First(A: Text): Text
    begin
        exit('text ' + A);
    end;
}

interface "LT IX IAddBase"
{
    procedure First(A: Integer): Text;
}

interface "LT IX IAddType" extends "LT IX IAddBase"
{
    procedure First(A: Text): Text;
}

interface "LT IX IAddCount" extends "LT IX IAddBase"
{
    procedure First(): Text;
}

interface "LT IX IAddOther"
{
    procedure Second(): Text;
}

interface "LT IX IAddList" extends "LT IX IAddBase", "LT IX IAddOther"
{
    procedure Second(A: Integer): Text;
}

codeunit 93569 "LT IX Impl Add Type" implements "LT IX IAddType"
{
    procedure First(A: Integer): Text
    begin
        exit('int ' + Format(A));
    end;

    procedure First(A: Text): Text
    begin
        exit('text ' + A);
    end;
}

codeunit 93570 "LT IX Impl Add Count" implements "LT IX IAddCount"
{
    procedure First(A: Integer): Text
    begin
        exit('one ' + Format(A));
    end;

    procedure First(): Text
    begin
        exit('zero');
    end;
}

codeunit 93571 "LT IX Impl Add List" implements "LT IX IAddList"
{
    procedure First(A: Integer): Text
    begin
        exit('first ' + Format(A));
    end;

    procedure Second(): Text
    begin
        exit('second');
    end;

    procedure Second(A: Integer): Text
    begin
        exit('second ' + Format(A));
    end;
}

codeunit 93591 "LT IX Multi Overloads"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Count_ZeroAndOneParameter()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Cnt";
        X: Interface "LT IX ICnt";
        Z: Interface "LT IX ICnt0";
        O: Interface "LT IX ICnt1";
    begin
        X := Impl;
        Observer.Observe('zero', X.First());
        Observer.Observe('one', X.First(5));
        Z := X;
        O := X;
        Observer.Observe('zero via base', Z.First());
        Observer.Observe('one via base', O.First(6));
        Observer.Expect('zero', 'zero');
        Observer.Expect('one', 'one 5');
        Observer.Expect('zero via base', 'zero');
        Observer.Expect('one via base', 'one 6');
        Observer.Verify();
    end;

    [Test]
    procedure CodeAndTextParameter()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Code";
        X: Interface "LT IX ICode";
        CA: Interface "LT IX ICodeA";
        CB: Interface "LT IX ICodeB";
        C: Code[10];
        T: Text;
    begin
        X := Impl;
        C := 'abc';
        T := 'def';
        Observer.Observe('code variable', X.First(C));
        Observer.Observe('text variable', X.First(T));
        CA := X;
        CB := X;
        Observer.Observe('code base', CA.First(C));
        Observer.Observe('code base text variable', CA.First(T));
        Observer.Observe('text base', CB.First(C));
        Observer.Expect('code variable', 'code ABC');
        Observer.Expect('text variable', 'text def');
        Observer.Expect('code base', 'code ABC');
        Observer.Expect('code base text variable', 'code DEF');
        Observer.Expect('text base', 'text ABC');
        Observer.Verify();
    end;

    [Test]
    procedure SameMemberThroughTwoBasesOfBases()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Trans";
        X: Interface "LT IX ITrX";
        B: Interface "LT IX ITrB";
        C: Interface "LT IX ITrC";
        A: Interface "LT IX ITrA";
        D: Interface "LT IX ITrD";
    begin
        X := Impl;
        B := X;
        C := X;
        Observer.Observe('first side', B.First());
        Observer.Observe('second side', C.First());
        A := B;
        D := C;
        Observer.Observe('top a', A.First());
        Observer.Observe('top d', D.First());
        Observer.Observe('a is d', Format(A is "LT IX ITrD"));
        Observer.Observe('a is derived', Format(A is "LT IX ITrX"));
        Observer.Expect('first side', 'trans');
        Observer.Expect('second side', 'trans');
        Observer.Expect('top a', 'trans');
        Observer.Expect('top d', 'trans');
        Observer.Expect('a is d', 'Yes');
        Observer.Expect('a is derived', 'Yes');
        Observer.Verify();
    end;

    [Test]
    procedure OtherParameterTypesThroughTwoBasesOfBases()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl TransParam";
        X: Interface "LT IX ITpX";
        B: Interface "LT IX ITpB";
        C: Interface "LT IX ITpC";
        A: Interface "LT IX ITpA";
    begin
        X := Impl;
        Observer.Observe('integer', X.First(1));
        Observer.Observe('text', X.First('t'));
        B := X;
        C := X;
        A := B;
        Observer.Observe('integer via base', B.First(2));
        Observer.Observe('text via base', C.First('u'));
        Observer.Observe('integer via top', A.First(3));
        Observer.Expect('integer', 'int 1');
        Observer.Expect('text', 'text t');
        Observer.Expect('integer via base', 'int 2');
        Observer.Expect('text via base', 'text u');
        Observer.Expect('integer via top', 'int 3');
        Observer.Verify();
    end;

    [Test]
    procedure DerivedAddsOverload_OtherParameterType()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Add Type";
        X: Interface "LT IX IAddType";
        B: Interface "LT IX IAddBase";
    begin
        X := Impl;
        Observer.Observe('integer', X.First(1));
        Observer.Observe('text', X.First('t'));
        B := X;
        Observer.Observe('integer via base', B.First(2));
        Observer.Expect('integer', 'int 1');
        Observer.Expect('text', 'text t');
        Observer.Expect('integer via base', 'int 2');
        Observer.Verify();
    end;

    [Test]
    procedure DerivedAddsOverload_OtherCount()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Add Count";
        X: Interface "LT IX IAddCount";
        B: Interface "LT IX IAddBase";
    begin
        X := Impl;
        Observer.Observe('zero', X.First());
        Observer.Observe('one', X.First(1));
        B := X;
        Observer.Observe('one via base', B.First(2));
        Observer.Expect('zero', 'zero');
        Observer.Expect('one', 'one 1');
        Observer.Expect('one via base', 'one 2');
        Observer.Verify();
    end;

    [Test]
    procedure DerivedWithListAddsOverloadOfSecondBase()
    var
        Observer: Codeunit "Probe Observer";
        Impl: Codeunit "LT IX Impl Add List";
        X: Interface "LT IX IAddList";
        B: Interface "LT IX IAddBase";
        O: Interface "LT IX IAddOther";
    begin
        X := Impl;
        Observer.Observe('first', X.First(1));
        Observer.Observe('second', X.Second());
        Observer.Observe('second with parameter', X.Second(2));
        B := X;
        O := X;
        Observer.Observe('first via base', B.First(3));
        Observer.Observe('second via base', O.Second());
        Observer.Expect('first', 'first 1');
        Observer.Expect('second', 'second');
        Observer.Expect('second with parameter', 'second 2');
        Observer.Expect('first via base', 'first 3');
        Observer.Expect('second via base', 'second');
        Observer.Verify();
    end;
}
