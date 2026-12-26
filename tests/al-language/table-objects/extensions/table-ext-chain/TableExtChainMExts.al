// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's tables of the table extension chain probe, in the main app.
// BC versions: 27, 28, 29

tableextension 62210 "LT TCO M Ext M1" extends "LT TCO TM1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62211 "LT TCO M Ext M2" extends "LT TCO TM2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62212 "LT TCO M Ext M3" extends "LT TCO TM3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62214 "LT TCO M Ext M5" extends "LT TCO TM5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62216 "LT TCO M Ext O1" extends "LT TCO TO1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62217 "LT TCO M Ext O2" extends "LT TCO TO2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62219 "LT TCO M Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62220 "LT TCO M Ext O5" extends "LT TCO TO5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62221 "LT TCO M Ext O6" extends "LT TCO TO6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

tableextension 62222 "LT TCO M Ext O7" extends "LT TCO TO7"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('M.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('M.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('M.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('M.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('M.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('M.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('M.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('M.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('M.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('M.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('M.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('M.AR');
    end;
}

