// Fixtures of "LT VTM Src Tests" (96982): a temporary record held by another codeunit, returned by a procedure or through
// an interface.

interface "LT VTM Src Source"
{
    procedure Buffer(): Record "LT VTM Src Row" temporary;
}

codeunit 96990 "LT VTM Src Impl" implements "LT VTM Src Source"
{
    var
        G: Record "LT VTM Src Row" temporary;

    procedure Buffer(): Record "LT VTM Src Row" temporary
    begin
        exit(G);
    end;

    procedure Put(Id: Integer)
    begin
        G.Id := Id;
        G.Insert();
    end;

    // Removes the rows: "LT VTM Src Move Tests" (96994) starts each test with its own content.
    procedure Reset()
    begin
        G.DeleteAll();
    end;

    procedure Cnt(): Integer
    begin
        exit(G.Count());
    end;

    procedure Take(V: Variant): Text
    var
        R: RecordRef;
    begin
        R.GetTable(V);
        exit(StrSubstNo('rows=%1', R.Count()));
    end;
}
