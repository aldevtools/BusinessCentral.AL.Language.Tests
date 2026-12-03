// @expect AL0582 | 'MNC Impl' does not implement the interface member 'MNC IBoth.Second'.
// Interface that extends a list of interfaces (al-runner issue 9865): a codeunit implements an interface that extends two interfaces and lacks a member of the second base (the message names the derived interface).
interface "MNC IFirst"
{
    procedure First();
}

interface "MNC ISecond"
{
    procedure Second();
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
    procedure Both();
}

codeunit 50000 "MNC Impl" implements "MNC IBoth"
{
    procedure First() begin end;
    procedure Both() begin end;
}
