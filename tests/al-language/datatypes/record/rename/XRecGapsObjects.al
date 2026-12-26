// local object: the table, table extension and subscriber layouts and the xRec writers at each site are what the tests measure.
// Objects of the xRec gap probe (al-runner 6924; the shapes al-runner pull request 10133 serves that the xRec whole-topic file
// XRecWholeObjects.al does not measure). Every read site logs Rec and xRec into "LT XRG Log"; Log.Site can keep the xRec Variant
// and then shows it, read through RecordRef.GetTable, at every later site (k=).
// Fixtures used: own objects 55450-55469 (this file), Probe Observer (codeunit 69160) in XRecGapsTests.al.
//   "LT XRG Kept Row": every table trigger, a table extension with every Before/On/After trigger, Insert/Modify/Delete/Rename event
//     subscribers. "LT XRG Write Row": OnRename, a table extension with rename triggers, rename event subscribers; each site can
//     write xRec. "LT XRG Rename L<t><e><s>": the eight layouts of the table's OnRename trigger (t), a table extension with rename
//     triggers (e) and bound rename event subscribers (s), 1 = yes, 0 = no.
table 55450 "LT XRG Kept Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    trigger OnInsert()
    begin
        Log.Site('T.I', Rec, xRec);
        if Log.GetWrite() = 'T.I' then
            xRec.FldC := 'TW';
    end;

    trigger OnModify()
    begin
        Log.Site('T.M', Rec, xRec);
        if Log.GetWrite() = 'T.M' then
            xRec.FldC := 'TW';
    end;

    trigger OnDelete()
    begin
        Log.Site('T.D', Rec, xRec);
        if Log.GetWrite() = 'T.D' then
            xRec.FldC := 'TW';
    end;

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
        if Log.GetWrite() = 'T.R' then
            xRec.FldC := 'TW';
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55451 "LT XRG Kept Row Ext" extends "LT XRG Kept Row"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeInsert()
    begin
        Log.Site('E.BI', Rec, xRec);
    end;

    trigger OnInsert()
    begin
        Log.Site('E.I', Rec, xRec);
    end;

    trigger OnAfterInsert()
    begin
        Log.Site('E.AI', Rec, xRec);
    end;

    trigger OnBeforeModify()
    begin
        Log.Site('E.BM', Rec, xRec);
    end;

    trigger OnModify()
    begin
        Log.Site('E.M', Rec, xRec);
    end;

    trigger OnAfterModify()
    begin
        Log.Site('E.AM', Rec, xRec);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Site('E.BD', Rec, xRec);
    end;

    trigger OnDelete()
    begin
        Log.Site('E.D', Rec, xRec);
    end;

    trigger OnAfterDelete()
    begin
        Log.Site('E.AD', Rec, xRec);
    end;

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
    end;
}

table 55452 "LT XRG Write Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";
        Helper: Codeunit "LT XRG Helper";

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
        if Log.GetWrite() = 'T.R' then
            xRec.FldC := 'TD';
        if Log.GetWrite() = 'T.R.proc' then
            AssignXRec();
        if Log.GetWrite() = 'T.R.helper' then
            Helper.WriteX(xRec);
    end;

    procedure XName(): Text
    begin
        Log.AddText('P.N ' + xRec.K + '|' + xRec.FldC);
        exit(xRec.FldC);
    end;

    procedure ReadXArg(Value: Text)
    begin
        Log.AddText('P.A ' + xRec.K + '|' + xRec.FldC + ' arg=' + Value);
    end;

    procedure InsertX()
    begin
        xRec.Insert(false);
    end;

    procedure AssignXRec()
    begin
        xRec.FldC := 'PMUT';
        Log.Site('P.AX', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55453 "LT XRG Write Row Ext" extends "LT XRG Write Row"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
        if Log.GetWrite() = 'E.BR' then
            xRec.FldC := 'EBW';
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
        if Log.GetWrite() = 'E.R' then
            xRec.FldC := 'ERW';
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
        if Log.GetWrite() = 'E.AR' then
            xRec.FldC := 'EAW';
    end;
}

table 55454 "LT XRG Rename L111"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55455 "LT XRG Rename L111 Ext" extends "LT XRG Rename L111"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
    end;
}

table 55456 "LT XRG Rename L110"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55457 "LT XRG Rename L110 Ext" extends "LT XRG Rename L110"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
    end;
}

table 55458 "LT XRG Rename L101"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

table 55459 "LT XRG Rename L100"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    trigger OnRename()
    begin
        Log.Site('T.R', Rec, xRec);
    end;

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

table 55460 "LT XRG Rename L011"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55461 "LT XRG Rename L011 Ext" extends "LT XRG Rename L011"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
    end;
}

table 55462 "LT XRG Rename L010"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

tableextension 55463 "LT XRG Rename L010 Ext" extends "LT XRG Rename L010"
{
    var
        Log: Codeunit "LT XRG Log";

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR', Rec, xRec);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R', Rec, xRec);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR', Rec, xRec);
    end;
}

table 55464 "LT XRG Rename L001"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

table 55465 "LT XRG Rename L000"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; FldA; Code[10]) { }
        field(3; FldB; Integer) { }
        field(4; FldC; Code[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRG Log";

    procedure ReadX()
    begin
        Log.Site('P.X', Rec, xRec);
        Log.AddText('P.XK ' + xRec.K + '|' + xRec.FldA + '|' + Format(xRec.FldB) + '|' + xRec.FldC);
    end;
}

codeunit 55466 "LT XRG Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        KeepAt: Text;
        WriteAt: Text;
        Kept: Variant;
        HasKept: Boolean;

    procedure Reset()
    begin
        Clear(Lines);
        Clear(Kept);
        KeepAt := '';
        WriteAt := '';
        HasKept := false;
    end;

    procedure SetKeep(Site: Text)
    begin
        KeepAt := Site;
    end;

    procedure SetWrite(Site: Text)
    begin
        WriteAt := Site;
    end;

    procedure GetWrite(): Text
    begin
        exit(WriteAt);
    end;

    // Logs Rec and xRec of a site. At the site named by SetKeep (first time only) the xRec Variant is kept; from then on every
    // line also shows the kept Variant read through RecordRef.GetTable (k=).
    procedure Site(SiteName: Text; R: Variant; X: Variant)
    var
        Line: Text;
    begin
        if (KeepAt <> '') and (SiteName = KeepAt) and not HasKept then begin
            Kept := X;
            HasKept := true;
        end;
        Line := SiteName + ' r=' + Fmt(R) + ' x=' + Fmt(X);
        if HasKept then
            Line += ' k=' + Fmt(Kept);
        Lines.Add(Line);
    end;

    // A site that has no xRec (the Insert and Delete trigger events).
    procedure SiteRec(SiteName: Text; R: Variant)
    var
        Line: Text;
    begin
        Line := SiteName + ' r=' + Fmt(R);
        if HasKept then
            Line += ' k=' + Fmt(Kept);
        Lines.Add(Line);
    end;

    procedure AddKept(Label: Text)
    begin
        if HasKept then
            Lines.Add(Label + ' k=' + Fmt(Kept))
        else
            Lines.Add(Label + ' k=none');
    end;

    procedure AddText(Value: Text)
    begin
        Lines.Add(Value);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;

    local procedure Fmt(V: Variant) Result: Text
    var
        RecRef: RecordRef;
        FieldRef: FieldRef;
        FieldNo: Integer;
    begin
        RecRef.GetTable(V);
        for FieldNo := 1 to 4 do begin
            if FieldNo > 1 then
                Result += '/';
            FieldRef := RecRef.Field(FieldNo);
            Result += Format(FieldRef.Value);
        end;
    end;
}

codeunit 55467 "LT XRG Subs"
{
    EventSubscriberInstance = Manual;

    var
        Log: Codeunit "LT XRG Log";

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure KeptRowOnBeforeInsert(var Rec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.SiteRec('S.BI ' + Format(RunTrigger), Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure KeptRowOnAfterInsert(var Rec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.SiteRec('S.AI ' + Format(RunTrigger), Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure KeptRowOnBeforeModify(var Rec: Record "LT XRG Kept Row"; var xRec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.BM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure KeptRowOnAfterModify(var Rec: Record "LT XRG Kept Row"; var xRec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.AM ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure KeptRowOnBeforeDelete(var Rec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.SiteRec('S.BD ' + Format(RunTrigger), Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure KeptRowOnAfterDelete(var Rec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.SiteRec('S.AD ' + Format(RunTrigger), Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure KeptRowOnBeforeRename(var Rec: Record "LT XRG Kept Row"; var xRec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Kept Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure KeptRowOnAfterRename(var Rec: Record "LT XRG Kept Row"; var xRec: Record "LT XRG Kept Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Write Row", 'OnBeforeRenameEvent', '', false, false)]
    local procedure WriteRowOnBeforeRename(var Rec: Record "LT XRG Write Row"; var xRec: Record "LT XRG Write Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
        if Log.GetWrite() = 'S.BR' then
            xRec.FldC := 'SW';
        if Log.GetWrite() = 'S.BR.key' then
            xRec.K := 'ZZ';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Write Row", 'OnAfterRenameEvent', '', false, false)]
    local procedure WriteRowOnAfterRename(var Rec: Record "LT XRG Write Row"; var xRec: Record "LT XRG Write Row"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
        if Log.GetWrite() = 'S.AR' then
            xRec.FldC := 'SAW';
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L111", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RenameL111OnBeforeRename(var Rec: Record "LT XRG Rename L111"; var xRec: Record "LT XRG Rename L111"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L111", 'OnAfterRenameEvent', '', false, false)]
    local procedure RenameL111OnAfterRename(var Rec: Record "LT XRG Rename L111"; var xRec: Record "LT XRG Rename L111"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L101", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RenameL101OnBeforeRename(var Rec: Record "LT XRG Rename L101"; var xRec: Record "LT XRG Rename L101"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L101", 'OnAfterRenameEvent', '', false, false)]
    local procedure RenameL101OnAfterRename(var Rec: Record "LT XRG Rename L101"; var xRec: Record "LT XRG Rename L101"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L011", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RenameL011OnBeforeRename(var Rec: Record "LT XRG Rename L011"; var xRec: Record "LT XRG Rename L011"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L011", 'OnAfterRenameEvent', '', false, false)]
    local procedure RenameL011OnAfterRename(var Rec: Record "LT XRG Rename L011"; var xRec: Record "LT XRG Rename L011"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L001", 'OnBeforeRenameEvent', '', false, false)]
    local procedure RenameL001OnBeforeRename(var Rec: Record "LT XRG Rename L001"; var xRec: Record "LT XRG Rename L001"; RunTrigger: Boolean)
    begin
        Log.Site('S.BR ' + Format(RunTrigger), Rec, xRec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRG Rename L001", 'OnAfterRenameEvent', '', false, false)]
    local procedure RenameL001OnAfterRename(var Rec: Record "LT XRG Rename L001"; var xRec: Record "LT XRG Rename L001"; RunTrigger: Boolean)
    begin
        Log.Site('S.AR ' + Format(RunTrigger), Rec, xRec);
    end;
}

codeunit 55468 "LT XRG Helper"
{
    procedure Touch(var X: Record "LT XRG Write Row")
    begin
        X.FldB := X.FldB;
    end;

    procedure WriteX(var X: Record "LT XRG Write Row")
    begin
        X.FldC := 'HW';
    end;

    procedure ReadVar(var X: Record "LT XRG Write Row")
    begin
        X.ReadX();
    end;

    procedure ReadVal(X: Record "LT XRG Write Row")
    begin
        X.ReadX();
    end;

    procedure RenameVar(var X: Record "LT XRG Write Row")
    begin
        X.Rename('K9');
        X.ReadX();
    end;
}
