// Fixture of tests/al-language/table-objects/extensions/cross-app-order, TxNameTests.al (names of the extensions against their object ids).

tableextension 65239 "LT TXN1 Za" extends "LT TX N1"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65241 "LT TXN2 Za" extends "LT TX N2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65245 "LT TXN3 Za" extends "LT TX N3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65248 "LT TXN4 Za" extends "LT TX N4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65252 "LT TXN5 Za" extends "LT TX N5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65255 "LT TXN6 Za" extends "LT TX N6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65258 "LT TXN7 Za" extends "LT TX N7"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65262 "LT TXN8 Za" extends "LT TX N8"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}

tableextension 65270 "LT TXN10 Za" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Za');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Za');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Za');
    end;
}
