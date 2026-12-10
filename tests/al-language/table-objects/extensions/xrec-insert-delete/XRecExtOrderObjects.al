// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// Main-app table extensions of XRecExtOrderTests.al (al-runner PR 10249 round 1): each logs its tag, Rec and xRec at the insert and delete
// triggers it declares into "XA XTO Log" of XApp A (tags as in tests/al-language-xapp-b/XtoXbExts.al).

tableextension 52540 "LT XTO ThreeAppsMain 1" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52541 "LT XTO ThreeAppsMain 2" extends "XA XTO ThreeAppsMain"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52542 "LT XTO Mixed 1" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52543 "LT XTO Mixed 2" extends "XA XTO Mixed"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52544 "LT XTO OneInMain 1" extends "XA XTO OneInMain"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52545 "LT XTO MsTable 1" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52546 "LT XTO MsTable 2" extends "Territory"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Code + '|' + Name, xRec.Code + '|' + xRec.Name);
    end;
}

tableextension 52606 "LT XTO Interleaved 1" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52607 "LT XTO Interleaved 2" extends "XA XTO Interleaved"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52547 "LT XTO ManyPerApp 1" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52548 "LT XTO ManyPerApp 2" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52549 "LT XTO ManyPerApp 3" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('M3.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M3.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M3.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52550 "LT XTO ManyPerApp 4" extends "XA XTO ManyPerApp"
{
    trigger OnBeforeInsert()
    begin
        L('M4.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M4.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M4.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52552 "LT XTO NameRev a" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Ma.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Ma.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Ma.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52551 "LT XTO NameRev b" extends "XA XTO NameRev"
{
    trigger OnBeforeInsert()
    begin
        L('Mb.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('Mb.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('Mb.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52553 "LT XTO XOneEach 1" extends "XA XTO XOneEach"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52554 "LT XTO XOneEach 2" extends "XA XTO XOneEach"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52555 "LT XTO XMixed 1" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52556 "LT XTO XMixed 2" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52557 "LT XTO XMixed 3" extends "XA XTO XMixed"
{
    trigger OnBeforeInsert()
    begin
        L('M3.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M3.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M3.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52558 "LT XTO XOneDeclares 1" extends "XA XTO XOneDeclares"
{
    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52559 "LT XTO XOneDeclares 2" extends "XA XTO XOneDeclares"
{
}

tableextension 52560 "LT XTO XOnePerAppOnInsert 1" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('M1.BI');
    end;

    trigger OnInsert()
    begin
        L('M1.I');
    end;

    trigger OnAfterInsert()
    begin
        L('M1.AI');
    end;

    trigger OnDelete()
    begin
        L('M1.D');
    end;

    trigger OnAfterDelete()
    begin
        L('M1.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}

tableextension 52561 "LT XTO XOnePerAppOnInsert 2" extends "XA XTO XOnePerAppOnInsert"
{
    trigger OnBeforeInsert()
    begin
        L('M2.BI');
    end;

    trigger OnAfterInsert()
    begin
        L('M2.AI');
    end;

    trigger OnAfterDelete()
    begin
        L('M2.AD');
    end;

    local procedure L(Tag: Text)
    var
        Log: Codeunit "XA XTO Log";
    begin
        Log.Add(Tag, Format("Entry No.") + '|' + Name + '|' + Stamp, Format(xRec."Entry No.") + '|' + xRec.Name + '|' + xRec.Stamp);
    end;
}
