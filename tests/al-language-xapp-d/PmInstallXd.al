// Probe of what "Page Metadata" and AllObj show during the install of another app (al-runner issue 9977, probe B): the install code of
// D runs the probe of fixture A's hub 54507, per database and per company (see tests/al-language-xapp-a/PmInstallXa.al). The table and the
// API page below are the objects of D the install code of A, B and D looks up. Install code must never fail: the hub reads and validates
// in TryFunctions that write nothing and writes only `if Insert() then;` into a DataPerCompany = false table.
// local object: the test asserts whether Page Metadata and AllObj show this page and table of D during the install of another app.

table 54520 "LT PMI XD Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Description; Text[100]) { }
    }

    keys { key(PK; "No.") { Clustered = true; } }
}

page 54521 "LT PMI XD Row API"
{
    APIGroup = 'pmi';
    APIPublisher = 'ltpmi';
    APIVersion = 'v1.0';
    DelayedInsert = true;
    EntityName = 'pmiXdRow';
    EntitySetName = 'pmiXdRows';
    PageType = API;
    SourceTable = "LT PMI XD Row";

    layout
    {
        area(Content)
        {
            field(number; Rec."No.") { }
            field(description; Rec.Description) { }
        }
    }
}

codeunit 54522 "LT PMI XD Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        Hub: Codeunit "LT PMI Hub";
    begin
        Hub.Probe('D', 'db');
    end;

    trigger OnInstallAppPerCompany()
    var
        Hub: Codeunit "LT PMI Hub";
    begin
        Hub.Probe('D', 'co');
    end;
}
