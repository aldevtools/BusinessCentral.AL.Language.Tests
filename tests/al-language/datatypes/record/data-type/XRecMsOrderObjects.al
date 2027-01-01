// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Objects of the trigger order cells in XRecMsMultiThreeTests.al (al-runner issues 6924, 9180): an own table with three table
// extensions of this app whose object id order, object name order and file order all differ.
// local object: the order of the extension triggers is the thing under test, so the table and its extensions are own objects.
// - "LT XRM Order" (81800): OnInsert and OnDelete log 'T.I' / 'T.D' with xRec's Name into "LT XRM Three Log".
// - The extensions (each logs '<letter>.<trigger> x=<xRec.Name>' in all six insert and delete triggers; the letter is the last
//   letter of its name):
//     81801 "LT XRM Order Ext C" in XRecMsOrderExtFile3.al
//     81802 "LT XRM Order Ext B" in XRecMsOrderExtFile1.al
//     81803 "LT XRM Order Ext A" in XRecMsOrderExtFile2.al
//   Object id order: C, B, A. Object name order: A, B, C. File order: B, A, C.

table 81800 "LT XRM Order"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        Log.Add('T.I x=' + xRec.Name);
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT XRM Three Log";
    begin
        Log.Add('T.D x=' + xRec.Name);
    end;
}
