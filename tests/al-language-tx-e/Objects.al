// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65091 "LT TX E B2 Ext" extends "LT TX B2"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('E.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('E.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 65092 "LT TX E B3 Ext" extends "LT TX B3"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('E.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('E.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 65093 "LT TX E B6 Ext" extends "LT TX B6"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('E.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('E.OD rf=' + Rec.GetFilters);
    end;
}

tableextension 65094 "LT TX E B8 Ext" extends "LT TX B8"
{
    var
        Log: Codeunit "LT TX Bulk Log";
    trigger OnModify()
    begin
        Log.Add('E.OM rk=' + Rec.CurrentKey + ' xk=' + xRec.CurrentKey);
    end;
    trigger OnDelete()
    begin
        Log.Add('E.OD rf=' + Rec.GetFilters);
    end;
}

