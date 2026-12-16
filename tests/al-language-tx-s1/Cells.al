// Fixture of tests/al-language/table-objects/extensions/cross-app-order (cross-app table extension order probe, runner PR 10793).

tableextension 65146 "LT TX C0 S1a Ext" extends "LT TX C0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65147 "LT TX C0 S1b Ext" extends "LT TX C0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1b.AR');
    end;
}

tableextension 65148 "LT TX C0 S1c Ext" extends "LT TX C0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1c.AR');
    end;
}

tableextension 65150 "LT TX C1 S1a Ext" extends "LT TX C1"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65151 "LT TX C2 S1a Ext" extends "LT TX C2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65153 "LT TX C2 S1b Ext" extends "LT TX C2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1b.AR');
    end;
}

tableextension 65154 "LT TX C3 S1a Ext" extends "LT TX C3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65155 "LT TX C3 S1b Ext" extends "LT TX C3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1b.AR');
    end;
}

tableextension 65157 "LT TX C3 S1c Ext" extends "LT TX C3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1c.AR');
    end;
}

tableextension 65159 "LT TX C4 S1a Ext" extends "LT TX C4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65163 "LT TX C5 S1a Ext" extends "LT TX C5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65165 "LT TX C5 S1b Ext" extends "LT TX C5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1b.AR');
    end;
}

tableextension 65167 "LT TX C6 S1a Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1a.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1a.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1a.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1a.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1a.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1a.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1a.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1a.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1a.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1a.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1a.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1a.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1a.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1a.AR');
    end;
}

tableextension 65169 "LT TX C6 S1b Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1b.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1b.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1b.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1b.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1b.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1b.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1b.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1b.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1b.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1b.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1b.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1b.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1b.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1b.AR');
    end;
}

tableextension 65171 "LT TX C6 S1c Ext" extends "LT TX C6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            begin
                Log.Add('S1c.BV');
            end;
            trigger OnAfterValidate()
            begin
                Log.Add('S1c.AV');
            end;
        }
    }
    var
        Log: Codeunit "LT TX Count Log";
    trigger OnBeforeInsert()
    begin
        Log.Add('S1c.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('S1c.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('S1c.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('S1c.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('S1c.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('S1c.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('S1c.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('S1c.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('S1c.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('S1c.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('S1c.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('S1c.AR');
    end;
}

