// @expect AL0582 | 'MNC IXC Impl' does not implement the interface member 'MNC IXC List.RootB'.
// @depends Base Application,System Application,AL Internals Test Fixture
// Interface that extends a list (al-runner issue 9946): a codeunit implements a list whose bases are interfaces of another app (the
// internals fixture app) and lacks the member of one base.
interface "MNC IXC List" extends "LT IXF RootA", "LT IXF RootB"
{
    procedure Own(): Text;
}

codeunit 50000 "MNC IXC Impl" implements "MNC IXC List"
{
    procedure RootA(): Text
    begin
    end;

    procedure Own(): Text
    begin
    end;
}
