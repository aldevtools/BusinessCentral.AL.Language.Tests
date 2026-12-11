// @expect AL0867 | The method 'First' is already declared in the interface 'MNC IFirst'
// Interface that extends a list of interfaces (al-runner issue 9865): an interface that extends one interface and declares a member of it again.
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IDerived" extends "MNC IFirst"
{
    procedure First();
}
