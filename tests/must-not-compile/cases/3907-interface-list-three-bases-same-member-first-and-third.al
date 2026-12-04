// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IA'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IC'
// Interface that extends a list of interfaces (al-runner issue 9865): three bases, the first and the third declare `First`: one AL0868 diagnostic for each of them, none for the second.
interface "MNC IA"
{
    procedure First(): Text;
}

interface "MNC IB"
{
    procedure Second(): Text;
}

interface "MNC IC"
{
    procedure First(): Text;
}

interface "MNC IX" extends "MNC IA", "MNC IB", "MNC IC"
{
}
