// @expect AL0867 | The method 'FIRST' is already declared in the interface 'MNC IBase2'
// @expect AL0867 | The method 'First' is already declared in the interface 'MNC IBase1'
// Interface that extends one interface (al-runner issue 9865): the derived interface declares the member again with another parameter name, and with another letter case: AL0867 for both (another parameter TYPE or COUNT is an overload and compiles: IxMultiExtendsOverloads.al).
interface "MNC IBase1"
{
    procedure First(A: Integer): Text;
}

interface "MNC IDerived1" extends "MNC IBase1"
{
    procedure First(B: Integer): Text;
}

interface "MNC IBase2"
{
    procedure First(): Text;
}

interface "MNC IDerived2" extends "MNC IBase2"
{
    procedure FIRST(): Text;
}
