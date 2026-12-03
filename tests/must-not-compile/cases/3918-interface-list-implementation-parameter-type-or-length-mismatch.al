// @expect AL0582 | 'MNC Impl code20-code10' does not implement the interface member 'MNC IBoth 5.First'.
// @expect AL0582 | 'MNC Impl int-bigint' does not implement the interface member 'MNC IBoth 1.First'.
// @expect AL0582 | 'MNC Impl par-code-text' does not implement the interface member 'MNC IBoth 2.First'.
// @expect AL0582 | 'MNC Impl par-int-text' does not implement the interface member 'MNC IBoth 0.First'.
// @expect AL0582 | 'MNC Impl par-text10-text' does not implement the interface member 'MNC IBoth 3.First'.
// @expect AL0582 | 'MNC Impl swap-order' does not implement the interface member 'MNC IBoth 4.First'.
// @expect AL0582 | 'MNC Impl text-text30' does not implement the interface member 'MNC IBoth 7.First'.
// @expect AL0582 | 'MNC Impl text10-text20' does not implement the interface member 'MNC IBoth 6.First'.
// @expect AL0582 | 'MNC Impl text30-text' does not implement the interface member 'MNC IBoth 8.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): the codeunit implements a member of a base with another parameter type (Integer and Text, Integer and BigInteger, Code and Text, Text[10] and Text), another order of two parameters, or another length of the return type (Code[20] and Code[10], Text[10] and Text[20], Text and Text[30], Text[30] and Text): AL0582 for each, the length counts.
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

codeunit 50000 "MNC Impl par-int-text" implements "MNC IBoth 0"
{
    procedure First(A: Text): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 1"
{
    procedure First(A: Integer): Text;
}

interface "MNC ISecond 1"
{
    procedure Second(): Text;
}

interface "MNC IBoth 1" extends "MNC IFirst 1", "MNC ISecond 1"
{
}

codeunit 50001 "MNC Impl int-bigint" implements "MNC IBoth 1"
{
    procedure First(A: BigInteger): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 2"
{
    procedure First(A: Code[20]): Text;
}

interface "MNC ISecond 2"
{
    procedure Second(): Text;
}

interface "MNC IBoth 2" extends "MNC IFirst 2", "MNC ISecond 2"
{
}

codeunit 50002 "MNC Impl par-code-text" implements "MNC IBoth 2"
{
    procedure First(A: Text): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 3"
{
    procedure First(A: Text[10]): Text;
}

interface "MNC ISecond 3"
{
    procedure Second(): Text;
}

interface "MNC IBoth 3" extends "MNC IFirst 3", "MNC ISecond 3"
{
}

codeunit 50003 "MNC Impl par-text10-text" implements "MNC IBoth 3"
{
    procedure First(A: Text): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 4"
{
    procedure First(A: Integer; B: Text): Text;
}

interface "MNC ISecond 4"
{
    procedure Second(): Text;
}

interface "MNC IBoth 4" extends "MNC IFirst 4", "MNC ISecond 4"
{
}

codeunit 50004 "MNC Impl swap-order" implements "MNC IBoth 4"
{
    procedure First(A: Text; B: Integer): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 5"
{
    procedure First(): Code[20];
}

interface "MNC ISecond 5"
{
    procedure Second(): Text;
}

interface "MNC IBoth 5" extends "MNC IFirst 5", "MNC ISecond 5"
{
}

codeunit 50005 "MNC Impl code20-code10" implements "MNC IBoth 5"
{
    procedure First(): Code[10] begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 6"
{
    procedure First(): Text[10];
}

interface "MNC ISecond 6"
{
    procedure Second(): Text;
}

interface "MNC IBoth 6" extends "MNC IFirst 6", "MNC ISecond 6"
{
}

codeunit 50006 "MNC Impl text10-text20" implements "MNC IBoth 6"
{
    procedure First(): Text[20] begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 7"
{
    procedure First(): Text;
}

interface "MNC ISecond 7"
{
    procedure Second(): Text;
}

interface "MNC IBoth 7" extends "MNC IFirst 7", "MNC ISecond 7"
{
}

codeunit 50007 "MNC Impl text-text30" implements "MNC IBoth 7"
{
    procedure First(): Text[30] begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 8"
{
    procedure First(): Text[30];
}

interface "MNC ISecond 8"
{
    procedure Second(): Text;
}

interface "MNC IBoth 8" extends "MNC IFirst 8", "MNC ISecond 8"
{
}

codeunit 50008 "MNC Impl text30-text" implements "MNC IBoth 8"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}
