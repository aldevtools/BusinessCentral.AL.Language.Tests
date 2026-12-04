// @min-al 18
// @expect AL0922 | The method 'First' cannot be used as the implementation for the interface method 'MNC IBoth 0.First' because it has 'OnPrem' scope.
// @expect AL0922 | The method 'First' cannot be used as the implementation for the interface method 'MNC IBoth 1.First' because it has 'OnPrem' scope.
// @expect AL0922 | The method 'Second' cannot be used as the implementation for the interface method 'MNC IBoth 2.Second' because it has 'OnPrem' scope.
// Interface that extends a list of interfaces (al-runner issue 9865): the codeunit implements a member of a base (first and second base, with and without a return value) with [Scope('OnPrem')]: AL0922 for each (as case 1377 for one interface). AL 16 and 17 do not report it. [Scope('Cloud')] compiles (IxMultiExtendsShapes.al).
interface "MNC IFirst 0"
{
    procedure First(): Text;
}

interface "MNC ISecond 0"
{
    procedure Second(): Text;
}

interface "MNC IBoth 0" extends "MNC IFirst 0", "MNC ISecond 0"
{
}

codeunit 50000 "MNC Impl scope-onprem" implements "MNC IBoth 0"
{
    [Scope('OnPrem')]
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 1"
{
    procedure First();
}

interface "MNC ISecond 1"
{
    procedure Second(): Text;
}

interface "MNC IBoth 1" extends "MNC IFirst 1", "MNC ISecond 1"
{
}

codeunit 50001 "MNC Impl scope-onprem-noret" implements "MNC IBoth 1"
{
    [Scope('OnPrem')]
    procedure First() begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 2"
{
    procedure First(): Text;
}

interface "MNC ISecond 2"
{
    procedure Second(): Text;
}

interface "MNC IBoth 2" extends "MNC IFirst 2", "MNC ISecond 2"
{
}

codeunit 50002 "MNC Impl s-scope-onprem" implements "MNC IBoth 2"
{
    procedure First(): Text begin exit(''); end;
    [Scope('OnPrem')]
    procedure Second(): Text begin exit(''); end;
}
