// @from 29
// @expect AL0867 | The method 'First' is already declared in the interface 'MNC IBase'
// @expect AL0867 | The method 'First' is already declared in the interface 'MNC IBase'
// Interface that extends one interface (al-runner issue 9865): the derived interface declares a member that has a default body in the base again, with and without a body (runtime 18.0, BC 29): AL0867 for both.
interface "MNC IBase"
{
    procedure First(): Text
    begin
        exit('a');
    end;
}

interface "MNC IDerived1" extends "MNC IBase"
{
    procedure First(): Text;
}

interface "MNC IDerived2" extends "MNC IBase"
{
    procedure First(): Text
    begin
        exit('b');
    end;
}
