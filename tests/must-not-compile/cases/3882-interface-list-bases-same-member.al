// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IFirst'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IOther'
// Interface that extends a list of interfaces (al-runner issue 9865): two bases of one interface declare the same procedure First() (one diagnostic at each base name).
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IOther"
{
    procedure First();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC IOther"
{
}
