// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-maximumdatasetsize-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10589 (report properties). Measured in a standalone app on BC 27.5, 28.5 and 29.0.
// Facts:
//   - tables and the log codeunit of the maximum-dataset-size probe.
// BC versions: 27 - 29
// local object: the tables and the trigger log shape the rows that the limit counts.

table 61900 "LT MDS Row"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

table 61901 "LT MDS Child"
{
    fields
    {
        field(1; ParentId; Integer) { }
        field(2; LineNo; Integer) { }
    }
    keys { key(PK; ParentId, LineNo) { Clustered = true; } }
}

table 61902 "LT MDS Side"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys { key(PK; Id) { Clustered = true; } }
}

codeunit 61903 "LT MDS Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Count_: Integer;
        SkipId: Integer;
        DoWrite: Boolean;

    procedure Reset(NewN: Integer; NewSkip: Integer; NewWrite: Boolean)
    begin
        Entries := '';
        Count_ := NewN;
        SkipId := NewSkip;
        DoWrite := NewWrite;
    end;

    procedure Add(Tag: Text)
    begin
        Entries += Tag + ' ';
    end;

    procedure Take(): Text
    begin
        exit(Entries);
    end;

    procedure N(): Integer
    begin
        exit(Count_);
    end;

    procedure IsSkipped(Id: Integer): Boolean
    begin
        exit(Id = SkipId);
    end;

    procedure WriteSide(): Boolean
    begin
        exit(DoWrite);
    end;
}
