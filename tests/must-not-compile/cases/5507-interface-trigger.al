// @expect AL0612 | An interface member must be a 'procedure'.
// A trigger in an interface: an interface member must be a procedure (no AL0162).
interface "MNC Run Interface"
{
    procedure P();
    trigger OnRun()
    begin
    end;
}
