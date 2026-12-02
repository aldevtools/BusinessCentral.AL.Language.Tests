// @expect AL0868 | The method 'RootA' from this interface is already declared in the interface 'LT IXF RootA' in the extension 'Must Not Compile' by 'AL Language'. It will not be possible to invoke this method via this interface.
// @expect AL0868 | The method 'RootA' from this interface is already declared in the interface 'MNC IXC Local' in the extension 'AL Internals Test Fixture' by 'AL Language'. It will not be possible to invoke this method via this interface.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 9946): a list of an interface of another app (the internals fixture app) and a local
// interface that both declare the member RootA. The compiler's texts name the extension of the OTHER interface in each diagnostic
// ("'LT IXF RootA' in the extension 'Must Not Compile'", "'MNC IXC Local' in the extension 'AL Internals Test Fixture'").
interface "MNC IXC Local"
{
    procedure RootA(): Text;
}

interface "MNC IXC List" extends "LT IXF RootA", "MNC IXC Local"
{
}
