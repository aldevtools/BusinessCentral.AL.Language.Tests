// @expect AL0162 | 'OnInit' is not a valid trigger for this object type. Check the object documentation for supported triggers.
// OnInit in a table (a page trigger; a table has OnInsert, OnModify, OnDelete and OnRename).
table 57700 "MNC Init Table"
{
    fields { field(1; Id; Integer) { } }
    keys { key(PK; Id) { Clustered = true; } }
    trigger OnInit()
    begin
    end;
}
