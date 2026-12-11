// @expect AL0852 | Interface 'MNC IA' cannot extend interface MNC IA since it causes a circular reference.
// Interface that extends a list of interfaces (al-runner issue 9865): an interface that extends itself.
interface "MNC IA" extends "MNC IA"
{
}
