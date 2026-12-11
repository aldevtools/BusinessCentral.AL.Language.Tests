// @expect AL0868 | The method '
// @expect AL0868 | The method '
// Interface that extends a list of interfaces (al-runner issue 9865): `First` and `FIRST` in two bases are the same name: AL0868 for both.
interface "MNC IA"
{
    procedure First(): Text;
}

interface "MNC IB"
{
    procedure FIRST(): Text;
}

interface "MNC IX" extends "MNC IA", "MNC IB"
{
}
