// @expect AL0867 | The method 'Second' is already declared in the interface 'MNC ISecond'
// Interface that extends a list of interfaces (al-runner issue 9865): an interface that extends two interfaces and declares a member of the second again.
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
    procedure Second();
}
