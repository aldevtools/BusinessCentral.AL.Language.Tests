// @expect AL0193 | Argument 2: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 2: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 3: cannot convert from 'Guid' to the type of Argument 1 'Media'
// @expect AL0193 | Argument 4: cannot convert from 'Guid' to the type of Argument 1 'Media'
// Tenant Media Set, Record.SetRange and Record.SetFilter on the Media ID column with a Guid (runner issue 10540, review of PR 10559): Media ID is a Media field, a Guid does not convert to Media. The FieldRef form FieldRef.SetRange(Guid) compiles.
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
