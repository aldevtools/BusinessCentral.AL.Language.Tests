// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/methods-auto/jsonarray/jsonarray-indexof-method
// Scope: in-scope
// Fixtures used: Assert.
// IndexOf of a value in an array read from text that holds elements of other types.

codeunit 68618 "JAI IndexOf Other Elements"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    [Test]
    procedure JsonArray_IndexOf_IntegerAndTextElements_MatchesSameKindOnly()
    // CLAIM: in [10,20,30,"x"] an Integer, BigInteger, Byte or Char finds the number, a Decimal, a Text of the digits, a Boolean and an Option do not, and a Text finds "x" only in the same case.
    var
        Arr: JsonArray;
        Dec: Decimal;
        BigInt: BigInteger;
        Small: Byte;
        Chr: Char;
        Opt: Option A,B,C;
    begin
        Arr.ReadFrom('[10,20,30,"x"]');
        BigInt := 20;
        Small := 20;
        Chr := 20;
        Assert.AreEqual('0,1,1,1,1,-1', StrSubstNo('%1,%2,%3,%4,%5,%6', Arr.IndexOf(10), Arr.IndexOf(20), Arr.IndexOf(BigInt), Arr.IndexOf(Small), Arr.IndexOf(Chr), Arr.IndexOf(99)), 'numbers');
        Dec := 20.0;
        Opt := Opt::B;
        Assert.AreEqual('-1,-1,-1,-1', StrSubstNo('%1,%2,%3,%4', Arr.IndexOf(Dec), Arr.IndexOf('20'), Arr.IndexOf(true), Arr.IndexOf(Opt)), 'other kinds');
        Assert.AreEqual('3,-1', StrSubstNo('%1,%2', Arr.IndexOf('x'), Arr.IndexOf('X')), 'texts');
    end;

    [Test]
    procedure JsonArray_IndexOf_TextsBeforeNumbersAndBoolean_SkipsTheTexts()
    // CLAIM: a number or Boolean does not match a text element of the same characters: IndexOf gives the later element of its own kind.
    var
        Arr: JsonArray;
        Dec: Decimal;
    begin
        Arr.ReadFrom('["x","20","10","true",true,1.5,10,20]');
        Dec := 1.5;
        Assert.AreEqual('6,7,5,4,-1', StrSubstNo('%1,%2,%3,%4,%5', Arr.IndexOf(10), Arr.IndexOf(20), Arr.IndexOf(Dec), Arr.IndexOf(true), Arr.IndexOf(false)), 'values');
        Assert.AreEqual('1,2,3', StrSubstNo('%1,%2,%3', Arr.IndexOf('20'), Arr.IndexOf('10'), Arr.IndexOf('true')), 'texts');
    end;

    [Test]
    procedure JsonArray_IndexOf_NumbersWithFraction_MatchDecimalNotInteger()
    // CLAIM: an element read as 20.0 is found by a Decimal and not by an Integer; 1 is found by an Integer and by an Option of ordinal 1, and false by a Boolean.
    var
        Arr: JsonArray;
        Dec: Decimal;
        Opt: Option A,B,C;
    begin
        Arr.ReadFrom('[20.0,10.0,1,0,false]');
        Dec := 20;
        Opt := Opt::B;
        Assert.AreEqual('0,-1,2,2,4', StrSubstNo('%1,%2,%3,%4,%5', Arr.IndexOf(Dec), Arr.IndexOf(20), Arr.IndexOf(1), Arr.IndexOf(Opt), Arr.IndexOf(false)), 'fractions');
    end;

    [Test]
    procedure JsonArray_IndexOf_NullObjectAndArrayElements_AreNotMatchedByValues()
    // CLAIM: IndexOf of a value passes over null, object and array elements, also when they hold the value.
    var
        Arr: JsonArray;
    begin
        Arr.ReadFrom('[null,{"a":10},[10],20]');
        Assert.AreEqual('3,-1,-1', StrSubstNo('%1,%2,%3', Arr.IndexOf(20), Arr.IndexOf(10), Arr.IndexOf('10')), 'containers');
    end;
}
