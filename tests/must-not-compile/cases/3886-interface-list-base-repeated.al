// @expect AL0587 | 'MNC IFirst' is already listed in the interface list.
// Interface that extends a list of interfaces (al-runner issue 9865): a base named twice in one extends list.
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC IFirst"
{
}
