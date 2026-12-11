// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IC'
// Interface that extends a list of interfaces (al-runner issue 9865): `First` reaches the derived interface from a base of the first base (returns Text) and from the second base (returns Integer): AL0868, once.
interface "MNC ITop"
{
    procedure First(): Text;
}

interface "MNC IB" extends "MNC ITop"
{
}

interface "MNC IC"
{
    procedure First(): Integer;
}

interface "MNC IX" extends "MNC IB", "MNC IC"
{
}
