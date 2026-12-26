// Table extensions of fixture C for tests/al-language/datatypes/record/fieldno/FieldNoGlobalFilterMatrixKeys.al (corpus PR 2363): each adds one Integer field to a table of fixture A.

tableextension 88556 "REC FNK XM Base E3" extends "REC FNK XM Base"
{
    fields
    {
        field(88518; ExC1; Integer) { }
    }
}

tableextension 88561 "REC FNK XM B E3" extends "REC FNK XM B"
{
    fields
    {
        field(88518; ExC1; Integer) { }
    }
}

tableextension 88566 "REC FNK XM C E3" extends "REC FNK XM C"
{
    fields
    {
        field(88518; ExC1; Integer) { }
    }
}

tableextension 88571 "REC FNK XM Late E3" extends "REC FNK XM Late"
{
    fields
    {
        field(88518; ExC1; Integer) { }
    }
}

tableextension 88576 "REC FNK XM All E3" extends "REC FNK XM All"
{
    fields
    {
        field(88518; ExC1; Integer) { }
    }
}

tableextension 88579 "REC FNK X2 Base E1" extends "REC FNK X2 Base"
{
    fields
    {
        field(88516; ExC1; Integer) { }
    }
}

tableextension 88581 "REC FNK X2 Late E1" extends "REC FNK X2 Late"
{
    fields
    {
        field(88516; ExC1; Integer) { }
    }
}

tableextension 88585 "REC FNK CT Many Trig 2 E2" extends "REC FNK CT Many Trig 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 88587 "REC FNK CT Many Trig 3 E2" extends "REC FNK CT Many Trig 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 88589 "REC FNK CT Many Trig 5 E2" extends "REC FNK CT Many Trig 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 88591 "REC FNK CT Many Trig 5 E5" extends "REC FNK CT Many Trig 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }
}

tableextension 88594 "REC FNK CT Many ExtTrig 2 E2" extends "REC FNK CT Many ExtTrig 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88596 "REC FNK CT Many ExtTrig 3 E2" extends "REC FNK CT Many ExtTrig 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88598 "REC FNK CT Many ExtTrig 5 E2" extends "REC FNK CT Many ExtTrig 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 54155 "REC FNK CT Many ExtTrig 5 E5" extends "REC FNK CT Many ExtTrig 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 54156 "REC FNK CT Many Sub 2 E2" extends "REC FNK CT Many Sub 2"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 54157 "REC FNK CT Many Sub 3 E2" extends "REC FNK CT Many Sub 3"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 54158 "REC FNK CT Many Sub 5 E2" extends "REC FNK CT Many Sub 5"
{
    fields
    {
        field(88532; X2; Integer) { }
    }
}

tableextension 54159 "REC FNK CT Many Sub 5 E5" extends "REC FNK CT Many Sub 5"
{
    fields
    {
        field(88535; X5; Integer) { }
    }
}
