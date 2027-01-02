// @expect AL0867 | The method 'WithRecord' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithTemporary' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithCodeunit' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithEnum' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithInterface' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @expect AL0867 | The method 'WithInterfaceList' is already declared in the interface 'LT IWF Types' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 10632): a local list declares members of a root of another app (the internals fixture
// app) again, one per object type of the parameter. Each is the same member.
interface "MNC IXW Local"
{
    procedure Local(): Text;
}

interface "MNC IXW List" extends "LT IWF Types", "MNC IXW Local"
{
    procedure WithRecord(P: Record "LT IWF Row"): Text;
    procedure WithTemporary(P: Record "LT IWF Row" temporary): Text;
    procedure WithCodeunit(P: Codeunit "LT IWF Tool"): Text;
    procedure WithEnum(P: Enum "LT IWF Color"): Text;
    procedure WithInterface(P: Interface "LT IWF T3 A"): Text;
    procedure WithInterfaceList(P: List of [Interface "LT IWF T3 A"]): Text;
}
