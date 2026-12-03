// @expect AL0867 | The method 'First' is already declared in the interface 'MNC ITop'
// @expect AL0867 | The method 'First' is already declared in the interface 'MNC ITop'
// Interface that extends interfaces (al-runner issue 9865): the derived interface declares again a member that it only inherits, one level down (single base), and through the base of its second base (list): AL0867 for both.
interface "MNC ITop"
{
    procedure First(): Text;
}

interface "MNC IMid" extends "MNC ITop"
{
}

interface "MNC IDerived1" extends "MNC IMid"
{
    procedure First(): Text;
}

interface "MNC IOther"
{
    procedure Second(): Text;
}

interface "MNC IDerived2" extends "MNC IOther", "MNC IMid"
{
    procedure First(): Text;
}
