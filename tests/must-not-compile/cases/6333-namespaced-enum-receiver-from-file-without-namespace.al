// A file without a namespace names a namespaced enum of Base Application as a receiver by its qualified name, without `Enum::`.
// The first namespace part does not resolve. The same line compiles in a file that declares a namespace.
// @expect AL0118 | The name 'Microsoft' does not exist in the current context.

codeunit 50000 "MNC NQ No Namespace"
{
    procedure P()
    var
        T: Text;
    begin
        T := Format(Microsoft.Sales.Document."Sales Document Type".FromInteger(1));
    end;
}
