// @expect AL0112 | '@''Cloud''' is not a valid attribute
// Verbatim text literal (al-runner issue 10185): the Scope attribute does not take a verbatim literal. [Scope('Cloud')] compiles;
// [Scope(@'Cloud')] does not. EventSubscriber (event and element name), HandlerFunctions, Obsolete and InherentPermissions take @'...':
// tests/al-language/text/verbatim-literals/. ExternalBusinessEvent and RequiredPermissions compiled with @'...' in a local compiler run only.
codeunit 50000 "MNC VL Scope"
{
    [Scope(@'Cloud')]
    procedure P()
    begin
    end;
}
