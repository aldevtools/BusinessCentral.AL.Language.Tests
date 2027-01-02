// @expect AL0867 | The method 'WithRecord' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithTemporary' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithCodeunit' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 10632): a local list declares members of a root of another app (the internals fixture
// app) again and names the parameter's object by its number or in other case. The object counts, not its spelling.
interface "MNC IXW Local"
{
    procedure Local(): Text;
}

interface "MNC IXW List" extends "LT IWF Types", "MNC IXW Local"
{
    procedure WithRecord(P: Record 61065): Text;
    procedure WithTemporary(P: Record "lt iwf row" temporary): Text;
    procedure WithCodeunit(P: Codeunit 61065): Text;
}
