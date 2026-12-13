// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Fixtures used: Probe Observer (69160); SAO Log (63000, SingleInstance, used by SAO Order Tests only)
// Probe (al-runner issue 9772): several table extensions of ONE app on one table. Each declares OnBeforeValidate and
//   OnAfterValidate in modify() of two base fields (one with, one without an OnValidate of the table) and all twelve table
//   triggers (OnBeforeInsert, OnInsert, OnAfterInsert and the same for Modify, Delete, Rename). Per table the object id
//   order, the object name order and the file order of the extensions disagree in a different way, so the logged order
//   tells which one BC follows. Written against local BC 27.5, 28.5 and 29.0 containers; the corpus CI matrix checks it.
// BC versions: 27, 28, 29

codeunit 63000 "SAO Log"
{
    SingleInstance = true;

    var
        Txt: Text;

    procedure Add(Entry: Text)
    begin
        if Txt <> '' then
            Txt += ';';
        Txt += Entry;
    end;

    procedure Get(): Text
    begin
        exit(Txt);
    end;

    procedure Reset()
    begin
        Txt := '';
    end;
}
