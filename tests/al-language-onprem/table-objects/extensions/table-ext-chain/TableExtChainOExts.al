// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's tables of the table extension chain probe, in the OnPrem test app.
// BC versions: 27, 28, 29

tableextension 98006 "LT TCO O Ext O1" extends "LT TCO TO1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('O.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('O.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('O.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('O.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('O.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('O.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('O.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('O.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('O.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('O.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('O.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('O.AR');
    end;
}

tableextension 98008 "LT TCO O Ext O3" extends "LT TCO TO3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('O.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('O.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('O.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('O.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('O.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('O.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('O.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('O.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('O.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('O.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('O.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('O.AR');
    end;
}

tableextension 98009 "LT TCO O Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('O.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('O.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('O.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('O.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('O.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('O.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('O.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('O.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('O.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('O.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('O.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('O.AR');
    end;
}

tableextension 98011 "LT TCO O Ext O6" extends "LT TCO TO6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('O.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('O.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('O.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('O.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('O.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('O.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('O.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('O.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('O.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('O.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('O.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('O.AR');
    end;
}

tableextension 98012 "LT TCO O Ext O7" extends "LT TCO TO7"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('O.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('O.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('O.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('O.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('O.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('O.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('O.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('O.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('O.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('O.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('O.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('O.AR');
    end;
}

