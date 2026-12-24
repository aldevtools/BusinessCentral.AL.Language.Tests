// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp C in the extension trigger order and xRec layout probe (main app test XRecExtOrderTests.al, al-runner PR 10249 round 1):
// each logs its tag, Rec and xRec at the insert and delete triggers it declares into "XA XTO Log" of XApp A (tags as in XtoXbExts.al).
// C's ids (52440-52462, Interleaved 52604-52605) lie below D's, so app order and id order differ.

tableextension 52440 "XC XTO TwoApps 1" extends "XA XTO TwoApps"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52441 "XC XTO TwoApps 2" extends "XA XTO TwoApps"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52442 "XC XTO ThreeApps 1" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52443 "XC XTO ThreeApps 2" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52444 "XC XTO ThreeAppsMain 1" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52445 "XC XTO ThreeAppsMain 2" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52446 "XC XTO Mixed 1" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52447 "XC XTO OneInMain 1" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52448 "XC XTO OneInMain 2" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52449 "XC XTO MsTable 1" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52450 "XC XTO MsTable 2" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52604 "XC XTO Interleaved 1" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52605 "XC XTO Interleaved 2" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52451 "XC XTO ManyPerApp 1" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52452 "XC XTO ManyPerApp 2" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52453 "XC XTO ManyPerApp 3" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('C3.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C3.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C3.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52454 "XC XTO ManyPerApp 4" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('C4.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C4.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C4.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52456 "XC XTO NameRev a" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Ca.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Ca.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Ca.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52455 "XC XTO NameRev b" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Cb.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Cb.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Cb.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52457 "XC XTO XOneEach 1" extends "XA XTO XOneEach"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52458 "XC XTO XMixed 1" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52459 "XC XTO XOneDeclares 1" extends "XA XTO XOneDeclares"
{
}

tableextension 52460 "XC XTO XOneDeclares 2" extends "XA XTO XOneDeclares"
{
}

tableextension 52461 "XC XTO XOnePerAppOnInsert 1" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('C1.BI');
    end;

    trigger OnInsert()
    begin
        L('C1.I');
    end;

    trigger OnAfterInsert()
    begin
        L('C1.AI');
    end;

    trigger OnDelete()
    begin
        L('C1.D');
    end;

    trigger OnAfterDelete()
    begin
        L('C1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52462 "XC XTO XOnePerAppOnInsert 2" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('C2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('C2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('C2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}
