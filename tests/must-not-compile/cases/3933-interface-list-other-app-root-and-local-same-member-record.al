// @expect AL0868 | The method 'WithRecord' from this interface is already declared in the interface 'LT IWF Types' in the extension 'Must Not Compile' by 'AL Language'. It will not be possible to invoke this method via this interface.
// @expect AL0868 | The method 'WithRecord' from this interface is already declared in the interface 'MNC IXW Local' in the extension 'AL Internals Test Fixture' by 'AL Language'. It will not be possible to invoke this method via this interface.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 10632): a root of another app (the internals fixture app) and a local base declare one
// member with a parameter of the same table.
interface "MNC IXW Local"
{
    procedure WithRecord(P: Record "LT IWF Row"): Text;
}

interface "MNC IXW List" extends "LT IWF Types", "MNC IXW Local"
{
}
