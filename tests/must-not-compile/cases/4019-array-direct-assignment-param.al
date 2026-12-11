// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// @expect AL0145 | Direct assignment is not valid for arrays. Use array indexing to assign individual elements or a loop to copy elements.
// Assigning an array to an array with := (al-runner PR 10204): in a procedure that takes an array parameter, neither a local array of the same shape nor one of another shape accepts the parameter. CopyArray (one-dimensional only) is the copy function.
codeunit 50000 "MNC Array Param Assign"
{
    local procedure Take(var M: array[3, 4] of Integer)
    var
        Same: array[3, 4] of Integer;
        Other: array[4, 3] of Integer;
    begin
        Same := M;
        Other := M;
        M := Same;
    end;
}
