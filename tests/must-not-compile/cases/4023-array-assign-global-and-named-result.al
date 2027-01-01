// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// Assigning an array to an array with := (al-runner PR 10642, measured on BC 27.5, 28.5 and 29.0): a named result from a global array, a global array
// from another global array, and a local array from a global array are all rejected. So a returned array can be built only by exit(Global), by element or
// by CopyArray; cases 2641 (call result) and 4019 (parameter) hold the other sources.
codeunit 50000 "MNC Array Assign Global"
{
    var
        Ints: array[3] of Integer;
        Other: array[3] of Integer;

    procedure NamedFromGlobal() R: array[3] of Integer
    begin
        R := Ints;
    end;

    procedure GlobalFromGlobal()
    begin
        Ints := Other;
    end;

    procedure LocalFromGlobal(): array[3] of Integer
    var
        L: array[3] of Integer;
    begin
        L := Ints;
        exit(L);
    end;
}
