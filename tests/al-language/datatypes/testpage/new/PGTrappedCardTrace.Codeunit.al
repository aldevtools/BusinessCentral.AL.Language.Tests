// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: Cloud-compatible
// BC versions: 27.5+
// local object: a single-instance trace counts the callbacks that the cases observe.
codeunit 50868 "PG Trapped Card Trace"
{
    SingleInstance = true;

    var
        HostNewCalls: Integer;
        PartCurrentCalls: Integer;

    procedure Reset()
    begin
        Clear(HostNewCalls);
        Clear(PartCurrentCalls);
    end;

    procedure HostNew()
    begin
        HostNewCalls += 1;
    end;

    procedure PartCurrent()
    begin
        PartCurrentCalls += 1;
    end;

    procedure HostNewCount(): Integer
    begin
        exit(HostNewCalls);
    end;

    procedure PartCurrentCount(): Integer
    begin
        exit(PartCurrentCalls);
    end;
}
