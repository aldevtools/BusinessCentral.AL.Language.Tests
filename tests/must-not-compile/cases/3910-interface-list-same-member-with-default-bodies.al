// @from 29
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IA1'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IA2'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IB1'
// @expect AL0868 | The method 'First' from this interface is already declared in the interface 'MNC IB2'
// Interface that extends a list of interfaces (al-runner issue 9865): `First` in two bases, with a default body in one base, and with a default body in both (runtime 18.0, BC 29): AL0868 for every base in both families.
interface "MNC IA1"
{
    procedure First(): Text
    begin
        exit('a');
    end;
}

interface "MNC IB1"
{
    procedure First(): Text;
}

interface "MNC IX1" extends "MNC IA1", "MNC IB1"
{
}

interface "MNC IA2"
{
    procedure First(): Text
    begin
        exit('a');
    end;
}

interface "MNC IB2"
{
    procedure First(): Text
    begin
        exit('b');
    end;
}

interface "MNC IX2" extends "MNC IA2", "MNC IB2"
{
}
