// @expect AL0867 | The method 'First' is already declared in the interface 'MNC IBase'
// Interface that extends one interface (al-runner issue 9865): the derived interface declares `First` again with another return type: AL0867 (the return type does not matter).
interface "MNC IBase"
{
    procedure First(): Text;
}

interface "MNC IDerived" extends "MNC IBase"
{
    procedure First(): Integer;
}
