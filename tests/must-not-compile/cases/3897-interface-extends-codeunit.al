// @expect AL0185 | Interface 'MNC Some Codeunit' is missing
// Interface that extends one name (al-runner issue 9865): the base is a codeunit, not an interface.
codeunit 50001 "MNC Some Codeunit"
{
}

interface "MNC IDerived" extends "MNC Some Codeunit"
{
}
