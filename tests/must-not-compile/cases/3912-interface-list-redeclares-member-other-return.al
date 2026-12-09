// @expect AL0867 | The method 'Second' is already declared in the interface 'MNC ISecond'
// Interface that extends a list of interfaces (al-runner issue 9865): the derived interface declares `Second` of its second base again with another return type: AL0867.
interface "MNC IFirst"
{
    procedure First(): Text;
}

interface "MNC ISecond"
{
    procedure Second(): Text;
}

interface "MNC IDerived" extends "MNC IFirst", "MNC ISecond"
{
    procedure Second(): Integer;
}
