// @expect AL0185 | Interface 'MNC Missing' is missing
// @expect AL0185 | Interface 'MNC Some Codeunit' is missing
// Interface that extends a list of interfaces (al-runner issue 9865): both bases are no interface (a codeunit and an unknown name), one diagnostic each. With only one bad base in a list the AL 18 compiler reports it once or twice from run to run, so no case holds for that.
codeunit 50001 "MNC Some Codeunit"
{
}

interface "MNC IDerived" extends "MNC Some Codeunit", "MNC Missing"
{
}
