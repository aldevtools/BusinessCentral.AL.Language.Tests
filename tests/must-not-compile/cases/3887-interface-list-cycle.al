// @expect AL0852 | Interface 'MNC IA' cannot extend interface MNC IB since it causes a circular reference.
// @expect AL0852 | Interface 'MNC IB' cannot extend interface MNC IA since it causes a circular reference.
// Interface that extends a list of interfaces (al-runner issue 9865): two interfaces that extend each other (one diagnostic per interface).
interface "MNC IA" extends "MNC IB"
{
}

interface "MNC IB" extends "MNC IA"
{
}
