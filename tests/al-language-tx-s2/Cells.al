// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65149 "LT TX C1 S2a Ext" extends "LT TX C1"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65152 "LT TX C2 S2a Ext" extends "LT TX C2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65156 "LT TX C3 S2a Ext" extends "LT TX C3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65158 "LT TX C4 S2a Ext" extends "LT TX C4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65160 "LT TX C4 S2b Ext" extends "LT TX C4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2b.AR');
    end;
}

tableextension 65161 "LT TX C4 S2c Ext" extends "LT TX C4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2c.AR');
    end;
}

tableextension 65162 "LT TX C5 S2a Ext" extends "LT TX C5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65164 "LT TX C5 S2b Ext" extends "LT TX C5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2b.AR');
    end;
}

tableextension 65166 "LT TX C5 S2c Ext" extends "LT TX C5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2c.AR');
    end;
}

tableextension 65168 "LT TX C6 S2a Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2a.AR');
    end;
}

tableextension 65170 "LT TX C6 S2b Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2b.AR');
    end;
}

tableextension 65172 "LT TX C6 S2c Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S2c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S2c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S2c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S2c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S2c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S2c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S2c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S2c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S2c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S2c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S2c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S2c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S2c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S2c.AR');
    end;
}

