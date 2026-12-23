// Fixture of tests/al-language/table-objects/extensions/cross-app-order, TxNameTests.al (names of the extensions against their object ids).

tableextension 65237 "LT TXN0 Sa" extends "LT TX N0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65236 "LT TXN0 Sb" extends "LT TX N0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65235 "LT TXN0 Sc" extends "LT TX N0"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;
}

tableextension 65240 "LT TXN1 Sa" extends "LT TX N1"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65238 "LT TXN1 Sb" extends "LT TX N1"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65243 "LT TXN2 Sa" extends "LT TX N2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65242 "LT TXN2 Sb" extends "LT TX N2"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65247 "LT TXN3 Sa" extends "LT TX N3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65246 "LT TXN3 Sb" extends "LT TX N3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65244 "LT TXN3 Sc" extends "LT TX N3"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;
}

tableextension 65251 "LT TXN4 Sa" extends "LT TX N4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65250 "LT TXN4 Sb" extends "LT TX N4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65249 "LT TXN4 Sc" extends "LT TX N4"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;
}

tableextension 65273 "LT TXN10 Sa" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sa');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sa');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sa');
    end;
}

tableextension 65272 "LT TXN10 Sb" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sb');
    end;
}

tableextension 65271 "LT TXN10 Sc" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sc');
    end;
}

tableextension 65269 "LT TXN10 Sd" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Sd');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Sd');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sd');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sd');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sd');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Sd');
    end;
}

tableextension 65268 "LT TXN10 Se" extends "LT TX N10"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Se');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Se');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Se');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Se');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Se');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Se');
    end;
}
