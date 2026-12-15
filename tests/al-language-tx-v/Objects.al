// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 53030 "LT TX V Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('V.BM');
    end;
}

tableextension 53031 "LT TX V Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('V.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('V.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

