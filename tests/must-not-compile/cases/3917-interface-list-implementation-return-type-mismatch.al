// @expect AL0582 | 'MNC Impl bool-int' does not implement the interface member 'MNC IBoth 5.First'.
// @expect AL0582 | 'MNC Impl code-text' does not implement the interface member 'MNC IBoth 2.First'.
// @expect AL0582 | 'MNC Impl date-datetime' does not implement the interface member 'MNC IBoth 4.First'.
// @expect AL0582 | 'MNC Impl dec-int' does not implement the interface member 'MNC IBoth 0.First'.
// @expect AL0582 | 'MNC Impl int-dec' does not implement the interface member 'MNC IBoth 1.First'.
// @expect AL0582 | 'MNC Impl ret-int-text' does not implement the interface member 'MNC IBoth 6.First'.
// @expect AL0582 | 'MNC Impl text-code' does not implement the interface member 'MNC IBoth 3.First'.
// Interface that extends a list of interfaces (al-runner issue 9865): the codeunit implements a member of a base with another scalar return type (Decimal and Integer both ways, Code and Text both ways, Date and DateTime, Boolean and Integer, Integer and Text): AL0582.
interface "MNC IFirst 0"
{
    procedure First(): Decimal;
}

interface "MNC ISecond 0"
{
    procedure Second(): Text;
}

interface "MNC IBoth 0" extends "MNC IFirst 0", "MNC ISecond 0"
{
}

codeunit 50000 "MNC Impl dec-int" implements "MNC IBoth 0"
{
    procedure First(): Integer begin exit(1); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 1"
{
    procedure First(): Integer;
}

interface "MNC ISecond 1"
{
    procedure Second(): Text;
}

interface "MNC IBoth 1" extends "MNC IFirst 1", "MNC ISecond 1"
{
}

codeunit 50001 "MNC Impl int-dec" implements "MNC IBoth 1"
{
    procedure First(): Decimal begin exit(1); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 2"
{
    procedure First(): Code[20];
}

interface "MNC ISecond 2"
{
    procedure Second(): Text;
}

interface "MNC IBoth 2" extends "MNC IFirst 2", "MNC ISecond 2"
{
}

codeunit 50002 "MNC Impl code-text" implements "MNC IBoth 2"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 3"
{
    procedure First(): Text;
}

interface "MNC ISecond 3"
{
    procedure Second(): Text;
}

interface "MNC IBoth 3" extends "MNC IFirst 3", "MNC ISecond 3"
{
}

codeunit 50003 "MNC Impl text-code" implements "MNC IBoth 3"
{
    procedure First(): Code[20] begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 4"
{
    procedure First(): Date;
}

interface "MNC ISecond 4"
{
    procedure Second(): Text;
}

interface "MNC IBoth 4" extends "MNC IFirst 4", "MNC ISecond 4"
{
}

codeunit 50004 "MNC Impl date-datetime" implements "MNC IBoth 4"
{
    procedure First(): DateTime begin exit(0DT); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 5"
{
    procedure First(): Boolean;
}

interface "MNC ISecond 5"
{
    procedure Second(): Text;
}

interface "MNC IBoth 5" extends "MNC IFirst 5", "MNC ISecond 5"
{
}

codeunit 50005 "MNC Impl bool-int" implements "MNC IBoth 5"
{
    procedure First(): Integer begin exit(1); end;
    procedure Second(): Text begin exit(''); end;
}

interface "MNC IFirst 6"
{
    procedure First(): Integer;
}

interface "MNC ISecond 6"
{
    procedure Second(): Text;
}

interface "MNC IBoth 6" extends "MNC IFirst 6", "MNC ISecond 6"
{
}

codeunit 50006 "MNC Impl ret-int-text" implements "MNC IBoth 6"
{
    procedure First(): Text begin exit(''); end;
    procedure Second(): Text begin exit(''); end;
}
