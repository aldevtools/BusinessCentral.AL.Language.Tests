// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IA'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IB'
// Interface that extends a list of interfaces (al-runner issue 9865): the same `First` with an Integer parameter, named `A` in one base and `B` in the other: AL0868 for both (parameter names do not matter).
interface "MNC IA"
{
    procedure First(A: Integer): Text;
}

interface "MNC IB"
{
    procedure First(B: Integer): Text;
}

interface "MNC IX" extends "MNC IA", "MNC IB"
{
}
