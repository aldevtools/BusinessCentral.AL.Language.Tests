// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// The table app of the table extension chain probe (TableExtChainTests.al in the main app and TableExtChainOnPremTests.al in the
// OnPrem test app): the log and one table per cell, each table with an extension in XApp A (A cells).
// singleinstance-shared-on-purpose: the extensions of three apps log into one session-wide log, so it is SingleInstance; both test codeunits drain it with Take() before their first statement and after every operation, so no state passes from one to the other.
// BC versions: 27, 28, 29

codeunit 99150 "LT TCO Log"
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

table 99151 "LT TCO TM1"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99152 "LT TCO TM2"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99153 "LT TCO TM3"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99154 "LT TCO TM4"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99155 "LT TCO TM5"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99156 "LT TCO TM6"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99157 "LT TCO TO1"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99158 "LT TCO TO2"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99159 "LT TCO TO3"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99160 "LT TCO TO4"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99161 "LT TCO TO5"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99162 "LT TCO TO6"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

table 99163 "LT TCO TO7"
{
    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

tableextension 99160 "LT TCO A Ext M1" extends "LT TCO TM1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99162 "LT TCO A Ext M3" extends "LT TCO TM3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99163 "LT TCO A Ext M4" extends "LT TCO TM4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99164 "LT TCO A Ext M5" extends "LT TCO TM5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99165 "LT TCO A Ext M6" extends "LT TCO TM6"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99166 "LT TCO A Ext O1" extends "LT TCO TO1"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99167 "LT TCO A Ext O2" extends "LT TCO TO2"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99168 "LT TCO A Ext O3" extends "LT TCO TO3"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99169 "LT TCO A Ext O4" extends "LT TCO TO4"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99170 "LT TCO A Ext O5" extends "LT TCO TO5"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

tableextension 99172 "LT TCO A Ext O7" extends "LT TCO TO7"
{
    var
        Log: Codeunit "LT TCO Log";

    trigger OnBeforeInsert()
    begin
        Log.Add('A.BI');
    end;
    trigger OnInsert()
    begin
        Log.Add('A.I');
    end;
    trigger OnAfterInsert()
    begin
        Log.Add('A.AI');
    end;
    trigger OnBeforeModify()
    begin
        Log.Add('A.BM');
    end;
    trigger OnModify()
    begin
        Log.Add('A.M');
    end;
    trigger OnAfterModify()
    begin
        Log.Add('A.AM');
    end;
    trigger OnBeforeDelete()
    begin
        Log.Add('A.BD');
    end;
    trigger OnDelete()
    begin
        Log.Add('A.D');
    end;
    trigger OnAfterDelete()
    begin
        Log.Add('A.AD');
    end;
    trigger OnBeforeRename()
    begin
        Log.Add('A.BR');
    end;
    trigger OnRename()
    begin
        Log.Add('A.R');
    end;
    trigger OnAfterRename()
    begin
        Log.Add('A.AR');
    end;
}

