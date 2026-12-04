// @expect AL0301 | A list must end with a member; not a separator ,.
// Interface that extends a list of interfaces (al-runner issue 9865): a comma after the last base of an extends list.
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst",
{
}
