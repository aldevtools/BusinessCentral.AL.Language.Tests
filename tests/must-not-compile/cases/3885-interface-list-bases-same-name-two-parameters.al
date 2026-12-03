// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IFirst'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IOther'
// Interface that extends a list of interfaces (al-runner issue 9865): two bases declare First(Integer; Text).
interface "MNC IFirst"
{
    procedure First(A: Integer; B: Text);
}

interface "MNC IOther"
{
    procedure First(A: Integer; B: Text);
}

interface "MNC IBoth" extends "MNC IFirst", "MNC IOther"
{
}
