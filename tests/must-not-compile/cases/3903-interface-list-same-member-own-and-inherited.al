// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IC'
// Interface that extends a list of interfaces (al-runner issue 9865): the first base gets `First` from a base of its own, the second base declares it. One AL0868 diagnostic, at the base that declares it itself.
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

interface "MNC IX" extends "MNC IB", "MNC IC"
{
}
