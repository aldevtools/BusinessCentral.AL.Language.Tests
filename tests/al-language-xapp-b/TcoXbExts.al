// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's tables of the table extension chain probe, in XApp B.
// BC versions: 27, 28, 29

tableextension 98830 "LT TCO B Ext M1" extends "LT TCO TM1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98831 "LT TCO B Ext M2" extends "LT TCO TM2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98832 "LT TCO B Ext M3" extends "LT TCO TM3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98833 "LT TCO B Ext M4" extends "LT TCO TM4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98834 "LT TCO B Ext M5" extends "LT TCO TM5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98835 "LT TCO B Ext M6" extends "LT TCO TM6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98836 "LT TCO B Ext O1" extends "LT TCO TO1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98837 "LT TCO B Ext O2" extends "LT TCO TO2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98838 "LT TCO B Ext O3" extends "LT TCO TO3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98839 "LT TCO B Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98840 "LT TCO B Ext O5" extends "LT TCO TO5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

tableextension 98841 "LT TCO B Ext O6" extends "LT TCO TO6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('B.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('B.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('B.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('B.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('B.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('B.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('B.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('B.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('B.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('B.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('B.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('B.AR');
    end;
}

