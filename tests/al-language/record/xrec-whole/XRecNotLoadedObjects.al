// Objects of the xRec probe for fields that are not loaded (al-runner 10948): own table with a loaded field (A), a field that is
// not loaded (B) and a field that is not loaded and that another variable changes in the database before the statement (C).
// Every table trigger, table extension trigger and table procedure called by an Insert or Delete event subscriber logs xRec and
// then Rec, one value per read, so a read that fails leaves the values read before it.
// Fixtures used: own objects 55432-55436 (this file and XRecNotLoadedTests.al), Probe Observer (codeunit 69160) in the test file.
table 55432 "LT XRN Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; K; Code[10]) { }
        field(2; A; Text[10]) { }
        field(3; B; Text[10]) { }
        field(4; C; Text[10]) { }
    }

    keys
    {
        key(PK; K) { Clustered = true; }
    }

    var
        Log: Codeunit "LT XRN Log";

    trigger OnModify()
    begin
        Log.Site('T.M');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnDelete()
    begin
        Log.Site('T.D');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnRename()
    begin
        Log.Site('T.R');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    procedure ReadX(Site: Text)
    begin
        Log.Site(Site);
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;
}

tableextension 55433 "LT XRN Row Ext" extends "LT XRN Row"
{
    var
        Log: Codeunit "LT XRN Log";

    trigger OnInsert()
    begin
        Log.Site('E.I');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnAfterInsert()
    begin
        Log.Site('E.AI');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnBeforeModify()
    begin
        Log.Site('E.BM');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnModify()
    begin
        Log.Site('E.M');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnAfterModify()
    begin
        Log.Site('E.AM');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnBeforeDelete()
    begin
        Log.Site('E.BD');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnDelete()
    begin
        Log.Site('E.D');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnAfterDelete()
    begin
        Log.Site('E.AD');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnBeforeRename()
    begin
        Log.Site('E.BR');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnRename()
    begin
        Log.Site('E.R');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;

    trigger OnAfterRename()
    begin
        Log.Site('E.AR');
        Log.Put('x=');
        Log.Put(xRec.K);
        Log.Put('/');
        Log.Put(xRec.A);
        Log.Put('/');
        Log.Put(xRec.B);
        Log.Put('/');
        Log.Put(xRec.C);
        Log.Put(' r=');
        Log.Put(Rec.K);
        Log.Put('/');
        Log.Put(Rec.A);
        Log.Put('/');
        Log.Put(Rec.B);
        Log.Put('/');
        Log.Put(Rec.C);
    end;
}

codeunit 55434 "LT XRN Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Site(Name: Text)
    begin
        Lines.Add(Name + ' ');
    end;

    procedure Put(Value: Text)
    begin
        Lines.Set(Lines.Count(), Lines.Get(Lines.Count()) + Value);
    end;

    procedure Count(): Integer
    begin
        exit(Lines.Count());
    end;

    procedure Line(Index: Integer): Text
    begin
        exit(Lines.Get(Index));
    end;
}

// Bound only by the *_Sub* tests. The Insert and Delete events have no xRec parameter: a table procedure on Rec reads xRec.
codeunit 55435 "LT XRN Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::"LT XRN Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure OnBeforeInsert(var Rec: Record "LT XRN Row")
    begin
        Rec.ReadX('S.BI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRN Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsert(var Rec: Record "LT XRN Row")
    begin
        Rec.ReadX('S.AI');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRN Row", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDelete(var Rec: Record "LT XRN Row")
    begin
        Rec.ReadX('S.BD');
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XRN Row", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDelete(var Rec: Record "LT XRN Row")
    begin
        Rec.ReadX('S.AD');
    end;
}
