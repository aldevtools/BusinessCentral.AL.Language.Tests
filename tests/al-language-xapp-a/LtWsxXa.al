// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-web-services
// Scope: in-scope
// Fixtures for al-language/platform/web-service-xml/LtWsxTests.al: the objects that webservices/*.xml of this app declares
// as web services.
// BC versions: 27 - 29

table 65019 "LT WSX Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 65010 "LT WSX XA Target"
{
    procedure Ping(): Text
    begin
        exit('pong');
    end;
}

codeunit 65011 "LT WSX XA Target Two"
{
    procedure Ping(): Text
    begin
        exit('two');
    end;
}

page 65010 "LT WSX XA List"
{
    PageType = List;
    SourceTable = "LT WSX Log";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

query 65010 "LT WSX XA Query"
{
    elements
    {
        dataitem(Log; "LT WSX Log")
        {
            column("Code"; "Code") { }
        }
    }
}
