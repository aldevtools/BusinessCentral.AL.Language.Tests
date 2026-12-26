// Table extensions of fixture B for tests/al-language/datatypes/record/fieldno/FieldNoGlobalFilterMatrixKeys.al (corpus PR 2363): each adds one Integer field to a table of fixture A.

tableextension 88554 "REC FNK XM Base E1" extends "REC FNK XM Base"
{
    fields
    {
        field(88516; ExB1; Integer) { }
    }
}

tableextension 88555 "REC FNK XM Base E2" extends "REC FNK XM Base"
{
    fields
    {
        field(88517; ExB2; Integer) { }
    }
}

tableextension 88559 "REC FNK XM B E1" extends "REC FNK XM B"
{
    fields
    {
        field(88516; ExB1; Integer) { }
    }
}

tableextension 88560 "REC FNK XM B E2" extends "REC FNK XM B"
{
    fields
    {
        field(88517; ExB2; Integer) { }
    }
}

tableextension 88564 "REC FNK XM C E1" extends "REC FNK XM C"
{
    fields
    {
        field(88516; ExB1; Integer) { }
    }
}

tableextension 88565 "REC FNK XM C E2" extends "REC FNK XM C"
{
    fields
    {
        field(88517; ExB2; Integer) { }
    }
}

tableextension 88569 "REC FNK XM Late E1" extends "REC FNK XM Late"
{
    fields
    {
        field(88516; ExB1; Integer) { }
    }
}

tableextension 88570 "REC FNK XM Late E2" extends "REC FNK XM Late"
{
    fields
    {
        field(88517; ExB2; Integer) { }
    }
}

tableextension 88574 "REC FNK XM All E1" extends "REC FNK XM All"
{
    fields
    {
        field(88516; ExB1; Integer) { }
    }
}

tableextension 88575 "REC FNK XM All E2" extends "REC FNK XM All"
{
    fields
    {
        field(88517; ExB2; Integer) { }
    }
}

tableextension 88583 "REC FNK CT Many Trig 1 E1" extends "REC FNK CT Many Trig 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 88584 "REC FNK CT Many Trig 2 E1" extends "REC FNK CT Many Trig 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 88586 "REC FNK CT Many Trig 3 E1" extends "REC FNK CT Many Trig 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 88588 "REC FNK CT Many Trig 5 E1" extends "REC FNK CT Many Trig 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 88590 "REC FNK CT Many Trig 5 E4" extends "REC FNK CT Many Trig 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }
}

tableextension 88592 "REC FNK CT Many ExtTrig 1 E1" extends "REC FNK CT Many ExtTrig 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88593 "REC FNK CT Many ExtTrig 2 E1" extends "REC FNK CT Many ExtTrig 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88595 "REC FNK CT Many ExtTrig 3 E1" extends "REC FNK CT Many ExtTrig 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88597 "REC FNK CT Many ExtTrig 5 E1" extends "REC FNK CT Many ExtTrig 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 88599 "REC FNK CT Many ExtTrig 5 E4" extends "REC FNK CT Many ExtTrig 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }

    trigger OnAfterInsert()
    begin
        Error('ran');
    end;
}

tableextension 54138 "REC FNK CT Many Sub 1 E1" extends "REC FNK CT Many Sub 1"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 54139 "REC FNK CT Many Sub 2 E1" extends "REC FNK CT Many Sub 2"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 61116 "REC FNK CT Many Sub 3 E1" extends "REC FNK CT Many Sub 3"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 61117 "REC FNK CT Many Sub 5 E1" extends "REC FNK CT Many Sub 5"
{
    fields
    {
        field(88531; X1; Integer) { }
    }
}

tableextension 61118 "REC FNK CT Many Sub 5 E4" extends "REC FNK CT Many Sub 5"
{
    fields
    {
        field(88534; X4; Integer) { }
    }
}
