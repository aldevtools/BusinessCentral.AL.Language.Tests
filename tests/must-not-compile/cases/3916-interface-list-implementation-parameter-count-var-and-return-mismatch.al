// @expect AL0582 | 'MNC Impl cnt-fewer' does not implement the interface member 'MNC IBoth 0.First'.
// @expect AL0582 | 'MNC Impl cnt-more' does not implement the interface member 'MNC IBoth 1.First'.
// @expect AL0582 | 'MNC Impl cnt-more2' does not implement the interface member 'MNC IBoth 2.First'.
// @expect AL0582 | 'MNC Impl non-vs-var' does not implement the interface member 'MNC IBoth 4.First'.
// @expect AL0582 | 'MNC Impl ret-base-only' does not implement the interface member 'MNC IBoth 5.First'.
// @expect AL0582 | 'MNC Impl ret-impl-only' does not implement the interface member 'MNC IBoth 6.First'.
// @expect AL0582 | 'MNC Impl var-vs-non' does not implement the interface member 'MNC IBoth 3.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): the codeunit implements a member of a base with another number of parameters (fewer, more), with `var` where the interface has none and the reverse, with a return value where the interface has none and the reverse: AL0582, the message names the derived interface.
interface "MNC IFirst 0"
{
    procedure First(A: Integer): Text;
}

interface "MNC ISecond 0"
{
    procedure Second(): Text;
}

interface "MNC IBoth 0" extends "MNC IFirst 0", "MNC ISecond 0"
{
}

codeunit 50000 "MNC Impl cnt-fewer" implements "MNC IBoth 0"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 1"
{
    procedure First(): Text;
}

interface "MNC ISecond 1"
{
    procedure Second(): Text;
}

interface "MNC IBoth 1" extends "MNC IFirst 1", "MNC ISecond 1"
{
}

codeunit 50001 "MNC Impl cnt-more" implements "MNC IBoth 1"
{
    procedure First(A: Integer): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 2"
{
    procedure First(A: Integer): Text;
}

interface "MNC ISecond 2"
{
    procedure Second(): Text;
}

interface "MNC IBoth 2" extends "MNC IFirst 2", "MNC ISecond 2"
{
}

codeunit 50002 "MNC Impl cnt-more2" implements "MNC IBoth 2"
{
    procedure First(A: Integer; B: Integer): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 3"
{
    procedure First(var A: Integer): Text;
}

interface "MNC ISecond 3"
{
    procedure Second(): Text;
}

interface "MNC IBoth 3" extends "MNC IFirst 3", "MNC ISecond 3"
{
}

codeunit 50003 "MNC Impl var-vs-non" implements "MNC IBoth 3"
{
    procedure First(A: Integer): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 4"
{
    procedure First(A: Integer): Text;
}

interface "MNC ISecond 4"
{
    procedure Second(): Text;
}

interface "MNC IBoth 4" extends "MNC IFirst 4", "MNC ISecond 4"
{
}

codeunit 50004 "MNC Impl non-vs-var" implements "MNC IBoth 4"
{
    procedure First(var A: Integer): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 5"
{
    procedure First(): Text;
}

interface "MNC ISecond 5"
{
    procedure Second(): Text;
}

interface "MNC IBoth 5" extends "MNC IFirst 5", "MNC ISecond 5"
{
}

codeunit 50005 "MNC Impl ret-base-only" implements "MNC IBoth 5"
{
    procedure First() begin end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 6"
{
    procedure First();
}

interface "MNC ISecond 6"
{
    procedure Second(): Text;
}

interface "MNC IBoth 6" extends "MNC IFirst 6", "MNC ISecond 6"
{
}

codeunit 50006 "MNC Impl ret-impl-only" implements "MNC IBoth 6"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}
