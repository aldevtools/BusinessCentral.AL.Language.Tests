// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's tables of the table extension chain probe, in XApp D (depends on A only, as B does; C depends on both).
// BC versions: 27, 28, 29

tableextension 98802 "LT TCO D Ext M3" extends "LT TCO TM3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('D.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('D.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('D.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('D.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('D.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('D.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('D.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('D.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('D.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('D.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('D.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('D.AR');
    end;
}

tableextension 98803 "LT TCO D Ext M4" extends "LT TCO TM4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('D.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('D.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('D.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('D.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('D.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('D.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('D.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('D.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('D.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('D.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('D.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('D.AR');
    end;
}

tableextension 98804 "LT TCO D Ext M5" extends "LT TCO TM5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('D.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('D.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('D.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('D.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('D.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('D.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('D.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('D.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('D.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('D.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('D.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('D.AR');
    end;
}

tableextension 98809 "LT TCO D Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('D.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('D.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('D.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('D.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('D.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('D.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('D.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('D.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('D.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('D.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('D.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('D.AR');
    end;
}

tableextension 98810 "LT TCO D Ext O5" extends "LT TCO TO5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('D.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('D.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('D.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('D.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('D.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('D.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('D.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('D.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('D.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('D.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('D.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('D.AR');
    end;
}

