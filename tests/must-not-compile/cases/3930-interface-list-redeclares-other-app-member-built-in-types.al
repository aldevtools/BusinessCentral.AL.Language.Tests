// @expect AL0867 | The method 'WithOption' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithDateFormula' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithRecordId' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithInStream' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithTextList' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithArray' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithLength' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 10632): a local list declares members of a root of another app (the internals fixture
// app) again, one per built-in parameter type. Each is the same member.
interface "MNC IXW Local"
{
    procedure Local(): Text;
}

interface "MNC IXW List" extends "LT IWF Types", "MNC IXW Local"
{
    procedure WithOption(P: Option): Text;
    procedure WithDateFormula(P: DateFormula): Text;
    procedure WithRecordId(P: RecordId): Text;
    procedure WithInStream(P: InStream): Text;
    procedure WithTextList(P: List of [Text]): Text;
    procedure WithArray(P: array[3] of Integer): Text;
    procedure WithLength(P: Text[10]): Text;
}
