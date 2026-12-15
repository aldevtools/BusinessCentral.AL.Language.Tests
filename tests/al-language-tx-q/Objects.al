// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65074 "LT TX Q Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('Q.BM');
    end;
}

tableextension 65075 "LT TX Q Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('Q.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('Q.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

