// Fixture of tests/al-language/table-objects/extensions/cross-app-order, TxNameTests.al (names of the extensions against their object ids).

codeunit 65223 "LT TX Name Log"
{
    SingleInstance = true;
    var
        Text1: Text;
    procedure Add(Tag: Text)
    begin
        if Text1 <> '' then
            Text1 += ' ';
        Text1 += Tag;
    end;
    procedure Take() Result: Text
    begin
        Result := Text1;
        Text1 := '';
    end;
}

table 65224 "LT TX N0"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65225 "LT TX N1"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65226 "LT TX N2"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65227 "LT TX N3"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65228 "LT TX N4"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 65229 "LT TX N5"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65253 "LT TXN5 Ta" extends "LT TX N5"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Ta');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Ta');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;
}

table 65230 "LT TX N6"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65256 "LT TXN6 Ta" extends "LT TX N6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Ta');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Ta');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;
}

tableextension 65254 "LT TXN6 Tb" extends "LT TX N6"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;
}

table 65231 "LT TX N7"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65260 "LT TXN7 Ta" extends "LT TX N7"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Ta');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Ta');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;
}

tableextension 65259 "LT TXN7 Tb" extends "LT TX N7"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;
}

tableextension 65257 "LT TXN7 Tc" extends "LT TX N7"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;
}

table 65232 "LT TX N8"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65261 "LT TXN8 Ta" extends "LT TX N8"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Ta');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Ta');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;
}

tableextension 65263 "LT TXN8 Tb" extends "LT TX N8"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;
}

table 65233 "LT TX N9"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

tableextension 65267 "LT TXN9 Ta" extends "LT TX N9"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Ta');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Ta');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Ta');
    end;
}

tableextension 65266 "LT TXN9 Tb" extends "LT TX N9"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tb');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tb');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tb');
    end;
}

tableextension 65265 "LT TXN9 Tc" extends "LT TX N9"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Tc');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Tc');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Tc');
    end;
}

tableextension 65264 "LT TXN9 Td" extends "LT TX N9"
{
    fields
    {
        modify(Name)
        {
            trigger OnBeforeValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('<Td');
            end;

            trigger OnAfterValidate()
            var
                Log: Codeunit "LT TX Name Log";
            begin
                Log.Add('>Td');
            end;
        }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Td');
    end;

    trigger OnModify()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Td');
    end;

    trigger OnRename()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Td');
    end;

    trigger OnDelete()
    var
        Log: Codeunit "LT TX Name Log";
    begin
        Log.Add('Td');
    end;
}

table 65234 "LT TX N10"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}
