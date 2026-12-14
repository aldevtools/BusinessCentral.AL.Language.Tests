// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Extensions of XApp A's tables of the table extension chain probe, in XApp C.
// BC versions: 27, 28, 29

tableextension 98150 "LT TCO C Ext M1" extends "LT TCO TM1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98151 "LT TCO C Ext M2" extends "LT TCO TM2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98152 "LT TCO C Ext M3" extends "LT TCO TM3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98153 "LT TCO C Ext M4" extends "LT TCO TM4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98155 "LT TCO C Ext M6" extends "LT TCO TM6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98156 "LT TCO C Ext O1" extends "LT TCO TO1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98157 "LT TCO C Ext O2" extends "LT TCO TO2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98159 "LT TCO C Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98160 "LT TCO C Ext O5" extends "LT TCO TO5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

tableextension 98161 "LT TCO C Ext O6" extends "LT TCO TO6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('C.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('C.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('C.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('C.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('C.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('C.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('C.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('C.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('C.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('C.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('C.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('C.AR');
    end;
}

