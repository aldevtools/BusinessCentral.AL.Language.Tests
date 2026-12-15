// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65084 "LT TX W Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('W.BM');
    end;
}

tableextension 65085 "LT TX W Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('W.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('W.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

