// @expect AL0831 | The method 'First' is not supported as the implementation for the interface method because it is a try function.
// Interface that extends a list of interfaces (al-runner issue 9865): the member of a base returns Boolean and the codeunit implements it with a try function: AL0831 (and not AL0582, as without a return value in 3919).
interface "MNC IFirst 0"
{
    procedure First(): Boolean;
}

interface "MNC ISecond 0"
{
    procedure Second(): Text;
}

interface "MNC IBoth 0" extends "MNC IFirst 0", "MNC ISecond 0"
{
}

codeunit 50000 "MNC Impl try-bool" implements "MNC IBoth 0"
{
    [TryFunction]
    procedure First() begin end;
    procedure Second(): Text begin exit(''); end;
}
