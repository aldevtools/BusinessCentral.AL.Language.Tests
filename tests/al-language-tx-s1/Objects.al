// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65054 "LT TX S1 Val Ext" extends "LT TX Val"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Log";
}

tableextension 65053 "LT TX S1 Ord Ext" extends "LT TX Ord"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S1.BM');
    end;
}

tableextension 65049 "LT TX S1 Log Ext" extends "LT TX Log"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1.AR');
    end;
}

tableextension 65050 "LT TX S1 Set Ext" extends "LT TX Set"
{
    trigger OnBeforeModify()
    begin
        Rec.Name := CopyStr(Rec.Name + '>S1', 1, 30);
    end;
    trigger OnModify()
    begin
        Rec.Qty := 1;
    end;
}

tableextension 65051 "LT TX S1 Err Ext" extends "LT TX Err"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S1'); Error('S1 stop');
    end;
}

tableextension 65052 "LT TX S1 Ms Ext" extends "Reason Code"
{
    var
        Log: Codeunit "LT TX Log";
    trigger OnBeforeModify()
    begin
        Log.Add('S1.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1.M');
    end;
}

