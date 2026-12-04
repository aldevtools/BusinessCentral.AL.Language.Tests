// @expect AL0867 | The method 'RootA' is already declared in the interface 'LT IXF RootA' in the extension 'AL Internals Test Fixture' by 'AL Language'.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 9946): a local interface that extends a root of another app (the internals fixture
// app) and declares the root's member again.
interface "MNC IXC Local"
{
    procedure Local(): Text;
}

interface "MNC IXC List" extends "LT IXF RootA", "MNC IXC Local"
{
    procedure RootA(): Text;
}
