// Cross-app fixture of the xRec probe of al-runner issues 9180 and 8986 (test: AL Language Coverage Tests app,
// table-objects/extensions/xrec-insert-delete/XRecInsDelTests.al).
// - "XA XRE Base Line": the base table of issue 8986. Its own OnInsert stores xRec."Serial No."; a table extension in the
//   dependent app reads xRec in its insert and delete triggers.

table 76390 "XA XRE Base Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; "Serial No."; Integer) { }
        field(3; "xRec Serial In Table OnInsert"; Integer) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    begin
        "xRec Serial In Table OnInsert" := xRec."Serial No.";
    end;
}
