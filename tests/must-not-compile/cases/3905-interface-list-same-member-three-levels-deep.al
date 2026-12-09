// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IC'
// Interface that extends a list of interfaces (al-runner issue 9865): the first base gets `First` from a base of a base, the second base declares it: still AL0868, once.
interface "MNC ITop"
{
    procedure First(): Text;
}

interface "MNC IB" extends "MNC ITop"
{
}

interface "MNC IB2" extends "MNC IB"
{
}

interface "MNC IC"
{
    procedure First(): Text;
}

interface "MNC IX" extends "MNC IB2", "MNC IC"
{
}
