// @expect AL0185 | Interface 'MNC Missing' is missing
// Interface that extends one name (al-runner issue 9865): the base does not exist.
interface "MNC IDerived" extends "MNC Missing"
{
    procedure First();
}
