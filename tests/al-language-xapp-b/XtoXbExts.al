// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp B in the extension trigger order and xRec layout probe (main app test XRecExtOrderTests.al, al-runner PR 10249 round 1):
// each logs its tag, Rec and xRec at the insert and delete triggers it declares into "XA XTO Log" of XApp A. Tags: app letter, then the
// number of the extension in id order within its app (NameRev: the letter of its name; there the lower id has the later name, and the
// extension with the earlier name comes first in the file). Interleaved uses 52600 and 52602 so that B and D ids interleave.

tableextension 52400 "XB XTO ThreeApps 1" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52401 "XB XTO ThreeApps 2" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52402 "XB XTO Mixed 1" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52403 "XB XTO OneInMain 1" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52404 "XB XTO OneInMain 2" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52405 "XB XTO MsTable 1" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52406 "XB XTO MsTable 2" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52600 "XB XTO Interleaved 1" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52602 "XB XTO Interleaved 2" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52407 "XB XTO ManyPerApp 1" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52408 "XB XTO ManyPerApp 2" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52409 "XB XTO ManyPerApp 3" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('B3.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B3.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B3.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52410 "XB XTO ManyPerApp 4" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('B4.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B4.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B4.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52412 "XB XTO NameRev a" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Ba.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Ba.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Ba.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52411 "XB XTO NameRev b" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Bb.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Bb.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Bb.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52413 "XB XTO XOneEach 1" extends "XA XTO XOneEach"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52414 "XB XTO XMixed 1" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52415 "XB XTO XOneDeclares 1" extends "XA XTO XOneDeclares"
{
}

tableextension 52416 "XB XTO XOneDeclares 2" extends "XA XTO XOneDeclares"
{
}

tableextension 52417 "XB XTO XOnePerAppOnInsert 1" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('B1.BI');
    end;

    trigger OnInsert()
    begin
        L('B1.I');
    end;

    trigger OnAfterInsert()
    begin
        L('B1.AI');
    end;

    trigger OnDelete()
    begin
        L('B1.D');
    end;

    trigger OnAfterDelete()
    begin
        L('B1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52418 "XB XTO XOnePerAppOnInsert 2" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('B2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('B2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('B2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}
