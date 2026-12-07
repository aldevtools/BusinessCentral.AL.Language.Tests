// @expect AL0122 | Cannot implicitly convert type 'Codeunit "MNC Split"' to 'Interface "MNC IBoth"'
// @expect AL0122 | Cannot implicitly convert type 'Codeunit "MNC Split"' to 'Interface "MNC IBoth"'
// @expect AL0133 | Argument 1: cannot convert from 'Codeunit "MNC Split"' to 'Interface "MNC IBoth"'
// @expect AL0133 | Argument 1: cannot convert from 'Codeunit "MNC Split"' to 'Interface "MNC IBoth"'
// Interface that extends a list of interfaces (al-runner issue 9865): a codeunit that implements the two bases directly (`implements IFirst, ISecond`) but not the derived interface is not convertible to the derived interface: assignment, argument and return value. The `as` form compiles and fails at run time (IxMultiExtendsShapes.al).
interface "MNC IFirst"
{
    procedure First(): Text;
}

interface "MNC ISecond"
{
    procedure Second(): Text;
}

interface "MNC IBoth" extends "MNC IFirst", "MNC ISecond"
{
    procedure Both(): Text;
}

codeunit 50000 "MNC Split" implements "MNC IFirst", "MNC ISecond"
{
    procedure First(): Text
    begin
        exit('1');
    end;

    procedure Second(): Text
    begin
        exit('2');
    end;
}

codeunit 50001 "MNC Users"
{
    procedure Assign()
    var
        Impl: Codeunit "MNC Split";
        B: Interface "MNC IBoth";
    begin
        B := Impl;
    end;

    procedure Parameter()
    var
        Impl: Codeunit "MNC Split";
    begin
        Take(Impl);
    end;

    procedure ListAdd()
    var
        Impl: Codeunit "MNC Split";
        Items: List of [Interface "MNC IBoth"];
    begin
        Items.Add(Impl);
    end;

    procedure ReturnValue(Impl: Codeunit "MNC Split") B: Interface "MNC IBoth"
    begin
        B := Impl;
    end;

    local procedure Take(B: Interface "MNC IBoth")
    begin
    end;
}
