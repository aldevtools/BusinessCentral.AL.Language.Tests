// Fixture of "LT UNI In Spelling Tests" (UniInSpelling.al): an interface in a namespace.
namespace ALLanguageTests.UniSpelling;

interface "LT UNI INamespaced"
{
    procedure Name(): Text;
}

codeunit 81726 "LT UNI Namespaced" implements "LT UNI INamespaced"
{
    procedure Name(): Text
    begin
        exit('n');
    end;
}
