// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/report/report-saveas-method
// Scope: in-scope
// Fixtures used: used by the reports of SfeFixtures.al and by test codeunit 80240
// Facts: a log of the triggers a report save runs. The variables of a codeunit keep their value when an error rolls the database back, so
//   the log can be read after a save that raises.
// BC versions: 27 - 29

codeunit 80235 "SFE Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Reset()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Entries <> '' then
            Entries += '>';
        Entries += Entry;
    end;

    procedure Read(): Text
    begin
        exit(Entries);
    end;
}
