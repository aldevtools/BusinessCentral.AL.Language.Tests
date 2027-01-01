// A namespaced enum of Base Application named by its plain name as a receiver, from a file in another namespace without `using`.
// @expect AL0118 | The name '"Sales Document Type"' does not exist in the current context.
namespace MNC.Probe;

codeunit 50000 "MNC NQ Plain Receiver"
{
    procedure P()
    var
        T: Text;
    begin
        T := Format("Sales Document Type".FromInteger(1));
    end;
}
