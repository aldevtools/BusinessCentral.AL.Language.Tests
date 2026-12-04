// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Table extensions of XApp D in the extension trigger order and xRec layout probe (main app test XRecExtOrderTests.al, al-runner PR 10249 round 1):
// each logs its tag, Rec and xRec at the insert and delete triggers it declares into "XA XTO Log" of XApp A (tags as in XtoXbExts.al).
// Interleaved uses 52601 and 52603 so that B and D ids interleave.

tableextension 52480 "XD XTO TwoApps 1" extends "XA XTO TwoApps"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52481 "XD XTO TwoApps 2" extends "XA XTO TwoApps"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52482 "XD XTO ThreeApps 1" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52483 "XD XTO ThreeApps 2" extends "XA XTO ThreeApps"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52484 "XD XTO ThreeAppsMain 1" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52485 "XD XTO ThreeAppsMain 2" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52486 "XD XTO Mixed 1" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52487 "XD XTO Mixed 2" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52488 "XD XTO OneInMain 1" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52489 "XD XTO OneInMain 2" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52490 "XD XTO MsTable 1" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52491 "XD XTO MsTable 2" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52601 "XD XTO Interleaved 1" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52603 "XD XTO Interleaved 2" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52492 "XD XTO ManyPerApp 1" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52493 "XD XTO ManyPerApp 2" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52494 "XD XTO ManyPerApp 3" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('D3.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D3.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D3.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52495 "XD XTO ManyPerApp 4" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('D4.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D4.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D4.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52497 "XD XTO NameRev a" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Da.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Da.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Da.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52496 "XD XTO NameRev b" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Db.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Db.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Db.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52498 "XD XTO XOneEach 1" extends "XA XTO XOneEach"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52499 "XD XTO XMixed 1" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52500 "XD XTO XMixed 2" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52501 "XD XTO XOneDeclares 1" extends "XA XTO XOneDeclares"
{
}

tableextension 52502 "XD XTO XOneDeclares 2" extends "XA XTO XOneDeclares"
{
}

tableextension 52503 "XD XTO XOnePerAppOnInsert 1" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('D1.BI');
    end;

    trigger OnInsert()
    begin
        L('D1.I');
    end;

    trigger OnAfterInsert()
    begin
        L('D1.AI');
    end;

    trigger OnDelete()
    begin
        L('D1.D');
    end;

    trigger OnAfterDelete()
    begin
        L('D1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52504 "XD XTO XOnePerAppOnInsert 2" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('D2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('D2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('D2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}
