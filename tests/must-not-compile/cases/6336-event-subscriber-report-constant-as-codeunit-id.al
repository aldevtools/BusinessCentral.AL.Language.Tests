// An EventSubscriber whose ObjectId is written with the word of another kind: the constant is only the object's id. With
// ObjectType::Codeunit and Report::"..." the compiler looks for the codeunit with the report's id, and never takes the codeunit
// that has the report's name, although that codeunit publishes the event. No codeunit has id 50000 here.
// With a codeunit of that id in a dependency app the same source compiles and binds to it: tests/al-language/events/general/
// ExtensionEventRowCells.al ("EVT EVR Row Tests").
// Proves: BC 27, 28 and 29 compilers.
// @expect AL0185 | Codeunit '50000' is missing

report 50000 "MNC Alone"
{
    ProcessingOnly = true;
}

codeunit 50001 "MNC Alone"
{
    [IntegrationEvent(false, false)]
    procedure OnX()
    begin
    end;
}

codeunit 50002 "MNC Alone Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Report::"MNC Alone", 'OnX', '', false, false)]
    local procedure OnX()
    begin
    end;
}
