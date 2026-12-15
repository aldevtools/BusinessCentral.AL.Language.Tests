// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 53020 "LT TX R Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('R.BM');
    end;
}

tableextension 53021 "LT TX R Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('R.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('R.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

