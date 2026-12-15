// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 53015 "LT TX S2 Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

tableextension 53014 "LT TX S2 Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S2.BM');
    end;
}

tableextension 53010 "LT TX S2 Log Ext" extends "LT TX Log"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2.AR');
    end;
}

tableextension 53011 "LT TX S2 Set Ext" extends "LT TX Set"
{
    trigger OnBeforeModify()
    begin
        Rec.Name := CopyStr(Rec.Name + '>S2', 1, 30);
    end;
    trigger OnModify()
    begin
        Rec.Qty := 2;
    end;
}

tableextension 53012 "LT TX S2 Err Ext" extends "LT TX Err"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S2');
    end;
}

tableextension 53013 "LT TX S2 Ms Ext" extends "Reason Code"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S2.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2.M');
    end;
}

