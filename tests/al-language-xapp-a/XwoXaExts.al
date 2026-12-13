// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's "XA XWO Wide" / "XA XWO Pair" in XApp A for the cross-app trigger order cells
// (tests/al-language/table-objects/extensions/xrec-insert-delete/XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56303 "XA XWO Wide Ext" extends "XA XWO Wide"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('A.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('A.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('A.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('A.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('A.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('A.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('A.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('A.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('A.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('A.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('A.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('A.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

tableextension 56304 "XA XWO Pair Z" extends "XA XWO Pair"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('A2.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('A2.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('A2.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('A2.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('A2.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('A2.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('A2.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('A2.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('A2.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('A2.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('A2.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('A2.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

tableextension 56305 "XA XWO Pair A" extends "XA XWO Pair"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('A1.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('A1.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('A1.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('A1.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('A1.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('A1.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('A1.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('A1.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('A1.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('A1.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('A1.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('A1.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
