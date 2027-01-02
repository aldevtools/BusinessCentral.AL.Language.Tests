// A report extension cannot nest a linked data item under one that an extension of the same app with a HIGHER object id adds.
// With a lower owner id it compiles (corpus codeunit "RXI Tests", C5_LinkOwnerLower).
// @expect AL0699 | The symbol 'Itm' cannot be referenced in this context. You can only reference symbols from the base object 'MNC Report', from extension objects defined in this app with an ID lower or equal to '50001', or from extension objects defined in dependencies.
report 50000 "MNC Report"
{
    dataset { dataitem(Head; Integer) { column(H; Number) { } dataitem(Line; Integer) { column(L; Number) { } } } }
}

reportextension 50002 "MNC Owner" extends "MNC Report"
{
    dataset { addafter(Line){ dataitem(Itm; Integer) { column(N; Number) { } } } }
}

reportextension 50001 "MNC Consumer" extends "MNC Report"
{
    dataset { addlast(Itm) { dataitem(Sub; Integer) { DataItemLinkReference = Itm; DataItemLink = Number = field(Number); column(S; Number) { } } } }
}
