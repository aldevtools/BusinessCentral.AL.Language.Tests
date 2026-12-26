// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// The main app's extensions of XApp A's "XA XWO Wide" and "XA XWO Pair" for the cross-app trigger order cells
// (XRecXwoOrderTests.al). See XApp A's XwoXaObjects.al.

tableextension 56312 "LT XWO Wide Ext" extends "XA XWO Wide"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('L.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('L.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('L.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('L.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('L.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('L.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('L.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('L.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('L.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('L.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('L.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('L.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}

tableextension 56313 "LT XWO Pair Ext" extends "XA XWO Pair"
{
    trigger OnBeforeInsert()
    begin
        LogTrigger('L.BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('L.I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('L.AI');
    end;

    trigger OnBeforeModify()
    begin
        LogTrigger('L.BM');
    end;

    trigger OnModify()
    begin
        LogTrigger('L.M');
    end;

    trigger OnAfterModify()
    begin
        LogTrigger('L.AM');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('L.BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('L.D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('L.AD');
    end;

    trigger OnBeforeRename()
    begin
        LogTrigger('L.BR');
    end;

    trigger OnRename()
    begin
        LogTrigger('L.R');
    end;

    trigger OnAfterRename()
    begin
        LogTrigger('L.AR');
    end;

    local procedure LogTrigger(TriggerName: Text)
    var
        Log: Codeunit "XA XWO Log";
    begin
        Log.Add(TriggerName + ' x=' + Format(xRec."Entry No.") + '/' + xRec.Name + ' r=' + Format(Rec."Entry No.") + '/' + Rec.Name);
    end;
}
