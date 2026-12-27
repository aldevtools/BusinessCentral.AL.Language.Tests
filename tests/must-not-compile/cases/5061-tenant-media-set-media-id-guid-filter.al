// @expect AL0193 | Argument 2: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 2: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 4: cannot convert from 'Guid' to the type of Argument 1 'Media'
// Tenant Media Set, Record.SetRange and Record.SetFilter on the Media ID column with a Guid (runner issue 10540): Media ID is a Media field, a Guid does not convert to Media. The FieldRef form FieldRef.SetRange(Guid) compiles.
// Same compiler rule as 2218 (SetFilter) and 2219 (SetRange), which use a table of this corpus with a Media field of its own; this case keeps the Microsoft table Tenant Media Set, (its Media ID column is the one the probe filters), and covers the four call shapes SetRange (one and two values) and SetFilter (one and two arguments).
// Compiled with the AL compiler 18.0.43.1464 against the symbols of BC 27.5, 28.5 and 29.0 (check-must-not-compile.py, one run per major): the six diagnostics above on all three majors; no @from/@until needed.
codeunit 50000 "MNC TMS Media ID Guid Filter"
{
    procedure Filter(Id: Guid)
    var
        TMS: Record "Tenant Media Set";
    begin
        TMS.SetRange("Media ID", Id);
        TMS.SetRange("Media ID", Id, Id);
        TMS.SetFilter("Media ID", '%1', Id);
        TMS.SetFilter("Media ID", '%1|%2', Id, Id);
    end;
}
