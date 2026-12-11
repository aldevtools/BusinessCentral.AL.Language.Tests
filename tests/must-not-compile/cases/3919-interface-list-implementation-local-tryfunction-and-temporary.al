// @expect AL0582 | 'MNC Impl local' does not implement the interface member 'MNC IBoth 0.First'.
// @expect AL0582 | 'MNC Impl nonvar-rec' does not implement the interface member 'MNC IBoth 4.First'.
// @expect AL0582 | 'MNC Impl s-cnt' does not implement the interface member 'MNC IBoth 6.Second'.
// @expect AL0582 | 'MNC Impl s-par-int-text' does not implement the interface member 'MNC IBoth 5.Second'.
// @expect AL0582 | 'MNC Impl temporary' does not implement the interface member 'MNC IBoth 2.First'.
// @expect AL0582 | 'MNC Impl temporary-rev' does not implement the interface member 'MNC IBoth 3.First'.
// @expect AL0582 | 'MNC Impl try-noret' does not implement the interface member 'MNC IBoth 1.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): the codeunit implements a member of a base with a local procedure, with a try function (the interface member has no return value), without or with `temporary` where the interface has the other, a `var` record where the interface has a value record, and in the SECOND base with another parameter type and another parameter count: AL0582 for each.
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

codeunit 50000 "MNC Impl local" implements "MNC IBoth 0"
{
    local procedure First(): Text begin exit(''); end;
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

codeunit 50001 "MNC Impl try-noret" implements "MNC IBoth 1"
{
    [TryFunction]
    procedure First() begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 2"
{
    procedure First(var R: Record Integer temporary);
}

interface "MNC ISecond 2"
{
    procedure Second(): Text;
}

interface "MNC IBoth 2" extends "MNC IFirst 2", "MNC ISecond 2"
{
}

codeunit 50002 "MNC Impl temporary" implements "MNC IBoth 2"
{
    procedure First(var R: Record Integer) begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 3"
{
    procedure First(var R: Record Integer);
}

interface "MNC ISecond 3"
{
    procedure Second(): Text;
}

interface "MNC IBoth 3" extends "MNC IFirst 3", "MNC ISecond 3"
{
}

codeunit 50003 "MNC Impl temporary-rev" implements "MNC IBoth 3"
{
    procedure First(var R: Record Integer temporary) begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 4"
{
    procedure First(R: Record Integer);
}

interface "MNC ISecond 4"
{
    procedure Second(): Text;
}

interface "MNC IBoth 4" extends "MNC IFirst 4", "MNC ISecond 4"
{
}

codeunit 50004 "MNC Impl nonvar-rec" implements "MNC IBoth 4"
{
    procedure First(var R: Record Integer) begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 5"
{
    procedure First(): Text;
}

interface "MNC ISecond 5"
{
    procedure Second(A: Integer): Text;
}

interface "MNC IBoth 5" extends "MNC IFirst 5", "MNC ISecond 5"
{
}

codeunit 50005 "MNC Impl s-par-int-text" implements "MNC IBoth 5"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(A: Text): Text begin exit(''); end;
}

interface "MNC IFirst 6"
{
    procedure First(): Text;
}

interface "MNC ISecond 6"
{
    procedure Second(): Text;
}

interface "MNC IBoth 6" extends "MNC IFirst 6", "MNC ISecond 6"
{
}

codeunit 50006 "MNC Impl s-cnt" implements "MNC IBoth 6"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(A: Integer): Text begin exit(''); end;
}
