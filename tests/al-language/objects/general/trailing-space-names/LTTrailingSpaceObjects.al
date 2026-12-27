// Fixtures for "LT Trailing Space Names": objects whose names end with a space (one with two),
// begin with a space, or hold two inner spaces. The odd names are the subject of the tests,
// so do not tidy them.
table 71412 "PkB Tab "
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Kind; Enum "PkB Enum ") { }
    }
    keys { key(PK; "No.") { } }
}

enum 71412 "PkB Enum "
{
    Extensible = false;
    value(0; A) { }
    value(1; "B ") { }
}

page 71412 "PkB Page "
{
    PageType = List;
    SourceTable = "PkB Tab ";

    layout
    {
        area(Content)
        {
            repeater(R)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

codeunit 71412 "PkB Cu "
{
    trigger OnRun()
    var
        State: Codeunit "PkB State";
    begin
        State.Add('ran');
    end;

    procedure Fire()
    begin
        OnFire();
    end;

    [IntegrationEvent(false, false)]
    local procedure OnFire()
    begin
    end;
}

codeunit 71413 "PkB Two  "
{
}

codeunit 71414 " PkB Lead"
{
}

codeunit 71415 "PkB  Inner"
{
}

codeunit 71416 "PkB State"
{
    SingleInstance = true;

    var
        Seen: List of [Text];

    procedure Add(Value: Text)
    begin
        Seen.Add(Value);
    end;

    procedure Has(Value: Text): Boolean
    begin
        exit(Seen.Contains(Value));
    end;

    procedure Reset()
    begin
        Clear(Seen);
    end;
}

codeunit 71417 "PkB Sub"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"PkB Cu ", 'OnFire', '', false, false)]
    local procedure OnFire()
    var
        State: Codeunit "PkB State";
    begin
        State.Add('fired');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PkB Tab ", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnIns(var Rec: Record "PkB Tab ")
    var
        State: Codeunit "PkB State";
    begin
        State.Add('inserted');
    end;
}

report 71412 "PkB Rep "
{
    ProcessingOnly = true;
    dataset { dataitem(T; "PkB Tab ") { } }
}

query 71412 "PkB Query "
{
    elements
    {
        dataitem(T; "PkB Tab ")
        {
            column(No; "No.") { }
        }
    }
}

xmlport 71412 "PkB Xml "
{
    schema
    {
        textelement(Root)
        {
            tableelement(T; "PkB Tab ")
            {
                fieldelement(No; T."No.") { }
            }
        }
    }
}

permissionset 71412 "PkB Set "
{
    Assignable = true;
    Permissions = table "PkB Tab " = X,
        tabledata "PkB Tab " = R,
        codeunit "PkB Cu " = X,
        codeunit "PkB Two  " = X,
        codeunit " PkB Lead" = X,
        codeunit "PkB  Inner" = X,
        page "PkB Page " = X,
        report "PkB Rep " = X,
        query "PkB Query " = X,
        xmlport "PkB Xml " = X;
}

permissionset 71413 "PkB Incl"
{
    Assignable = true;
    IncludedPermissionSets = "PkB Set ";
}
