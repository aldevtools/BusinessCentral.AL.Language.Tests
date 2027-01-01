// @expect AL0797 | Table 'MNC Moved 5580' is moved. Reason: Moved to another app.. Tag: 1.0.
// Every site names the Moved table with its namespace and compiles, except the Database:: at the end of the file (one AL0797).
// Found for al-runner issue 10956 (the compiler checks every site that names a Moved table, not only TableRelation).
namespace MNCMovedNs;

table 57590 "MNC Moved 5580"
{
    ObsoleteState = Moved;
    ObsoleteReason = 'Moved to another app.';
    ObsoleteTag = '1.0';
    MovedTo = '5c6d7e8f-1a2b-4c3d-9e0f-a1b2c3d4e5f8';

    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Amt; Decimal) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57591 "MNC Other 5580"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 57592 "MNC Host 5580"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Rel; Code[20]) { TableRelation = MNCMovedNs."MNC Moved 5580"; }
        field(3; RelWhere; Code[20]) { TableRelation = MNCMovedNs."MNC Moved 5580".Code where (Code = filter(<>'')); }
        field(4; RelCond; Code[20]) { TableRelation = if (Id = filter(1 | 2)) MNCMovedNs."MNC Moved 5580" else "MNC Other 5580"; }
        field(5; Total; Integer) { FieldClass = FlowField; CalcFormula = count(MNCMovedNs."MNC Moved 5580"); }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 57593 "MNC Page 5580"
{
    PageType = Card;
    SourceTable = MNCMovedNs."MNC Moved 5580";

    layout
    {
        area(Content) { field(Code; Rec.Code) { } }
    }
}

report 57594 "MNC Report 5580"
{
    Permissions = tabledata MNCMovedNs."MNC Moved 5580" = R;

    dataset
    {
        dataitem(D; MNCMovedNs."MNC Moved 5580") { column(Code; Code) { } }
    }
}

query 57595 "MNC Query 5580"
{
    elements
    {
        dataitem(D; MNCMovedNs."MNC Moved 5580") { column(Code; Code) { } }
    }
}

xmlport 57596 "MNC XmlPort 5580"
{
    schema
    {
        textelement(Root)
        {
            tableelement(E; MNCMovedNs."MNC Moved 5580") { fieldelement(C; E.Code) { } }
        }
    }
}

codeunit 57597 "MNC TableNo 5580"
{
    TableNo = MNCMovedNs."MNC Moved 5580";
    Permissions = tabledata MNCMovedNs."MNC Moved 5580" = R;

    trigger OnRun()
    begin
    end;
}

permissionset 57598 "MNC PS 5580"
{
    Assignable = true;
    Permissions = tabledata MNCMovedNs."MNC Moved 5580" = R, table MNCMovedNs."MNC Moved 5580" = X;
}

codeunit 57599 "MNC CU 5580"
{
    var
        G: Record MNCMovedNs."MNC Moved 5580";

    procedure P(R: Record MNCMovedNs."MNC Moved 5580") Ret: Record MNCMovedNs."MNC Moved 5580"
    var
        L: Record MNCMovedNs."MNC Moved 5580" temporary;
    begin
        L.Init();
    end;

    // the one refused name: Database:: takes no qualified name
    procedure Id(): Integer
    begin
        exit(Database::MNCMovedNs."MNC Moved 5580");
    end;
}
