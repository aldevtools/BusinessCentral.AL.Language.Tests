// A partly qualified enum receiver: the caller sits in namespace Microsoft and writes Sales.Document."Sales Document Type".
// @expect AL0118 | The name 'Sales' does not exist in the current context.
namespace Microsoft;

codeunit 50000 "MNC NQ Partial Receiver"
{
    procedure P()
    var
        T: Text;
    begin
        T := Format(Sales.Document."Sales Document Type".FromInteger(1));
    end;
}
