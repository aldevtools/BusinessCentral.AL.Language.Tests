// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IC'
// Interface that extends a list of interfaces (al-runner issue 9865): the second base gets `First` from a base of its own, the first base declares it. One AL0868 diagnostic.
interface "MNC ITop"
{
    procedure First(): Text;
}

interface "MNC IB" extends "MNC ITop"
{
}

interface "MNC IC"
{
    procedure First(): Text;
}

interface "MNC IX" extends "MNC IC", "MNC IB"
{
}
