// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IFirst'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IOther'
// Interface that extends a list of interfaces (al-runner issue 9865): two bases declare First() with another return type: still the same member.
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
    procedure First(): Integer;
}

interface "MNC IBoth" extends "MNC IFirst", "MNC IOther"
{
}
