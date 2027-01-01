// @expect AL0162 | '"OnRun"' is not a valid trigger
// A quoted trigger name is compared with its quotes, so a quoted known name is no trigger.
codeunit 55706"MNC TN Codeunit 6364"
{
    trigger "OnRun"()
    begin
    end;
}
