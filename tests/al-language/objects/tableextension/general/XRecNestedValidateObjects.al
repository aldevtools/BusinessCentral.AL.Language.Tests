// Objects of the xRec probe in XRecNestedValidateTests.Codeunit.al (al-runner issues 10948 and 6924): a table whose field OnValidate
// and integration events host a nested Insert(true) of a second row of the same table, a table extension with the insert triggers
// and field triggers, and a subscriber that calls one record method on the var Rec during OnInsert.
// A table cannot call a procedure of its own table extension (AL0132), so the extension-procedure host runs from the subscriber.
// BC versions: 27, 28, 29
// local object: the subject table: its field OnValidate, OnInsert and two integration events are the hosts under test.
table 76934 "LT XNV Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
        field(2; Val; Text[30])
        {
            trigger OnValidate()
            var
                Log: Codeunit "LT XNV Log";
            begin
                Log.Add('V.Val', Rec, xRec);
            end;
        }
        field(3; Qty; Integer)
        {
            Caption = 'Quantity Caption';
            trigger OnValidate()
            var
                N: Record "LT XNV Row";
                Setup: Codeunit "LT XNV Setup";
                Log: Codeunit "LT XNV Log";
                Nest: Codeunit "LT XNV Nest";
            begin
                if not Setup.Hosting() then
                    exit;
                Log.Add('FV', Rec, xRec);
                if Setup.Take('DIR') then begin
                    N.Init();
                    N.K := 'NEW';
                    N.Val := 'buf';
                    N.Insert(true);
                end;
                if Setup.Take('CU') then
                    Nest.InsertNew();
                if Setup.Take('TAB') then
                    TabInsert();
                if Setup.Take('TABREC') then
                    Rec.TabInsert();
                OnValidateQty(Rec, xRec);
                Log.Add('FV after', Rec, xRec);
            end;
        }
    }
    keys { key(PK; K) { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "LT XNV Log";
    begin
        Log.Add('T', Rec, xRec);
        if Qty <> 0 then begin
            OnInsertCheck(Rec, xRec);
            Log.Add('T after', Rec, xRec);
        end;
    end;

    procedure TabInsert()
    var
        N: Record "LT XNV Row";
    begin
        N.Init();
        N.K := 'NEW';
        N.Val := 'buf';
        N.Insert(true);
    end;

    [IntegrationEvent(false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XNV Row"; xRow: Record "LT XNV Row")
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnValidateQty(var Row: Record "LT XNV Row"; xRow: Record "LT XNV Row")
    begin
    end;
}

// local object: the six-slot insert triggers and field triggers of an extension are what the cells measure.
tableextension 76935 "LT XNV Row Ext" extends "LT XNV Row"
{
    fields
    {
        field(76935; XQty; Integer)
        {
            DataClassification = SystemMetadata;
            trigger OnValidate()
            var
                N: Record "LT XNV Row";
                Setup: Codeunit "LT XNV Setup";
                Log: Codeunit "LT XNV Log";
            begin
                Log.Add('XFV', Rec, xRec);
                if Setup.Take('XFV') then begin
                    N.Init();
                    N.K := 'NEW';
                    N.Val := 'buf';
                    N.Insert(true);
                end;
                Log.Add('XFV after', Rec, xRec);
            end;
        }
        modify(Qty)
        {
            trigger OnBeforeValidate()
            var
                N: Record "LT XNV Row";
                Setup: Codeunit "LT XNV Setup";
                Log: Codeunit "LT XNV Log";
            begin
                if Setup.Take('XBV') then begin
                    Log.Add('XBV', Rec, xRec);
                    N.Init();
                    N.K := 'NEW';
                    N.Val := 'buf';
                    N.Insert(true);
                    Log.Add('XBV after', Rec, xRec);
                end;
            end;

            trigger OnAfterValidate()
            var
                N: Record "LT XNV Row";
                Setup: Codeunit "LT XNV Setup";
                Log: Codeunit "LT XNV Log";
            begin
                if Setup.Take('XAV') then begin
                    Log.Add('XAV', Rec, xRec);
                    N.Init();
                    N.K := 'NEW';
                    N.Val := 'buf';
                    N.Insert(true);
                    Log.Add('XAV after', Rec, xRec);
                end;
            end;
        }
    }

    trigger OnBeforeInsert()
    var
        Log: Codeunit "LT XNV Log";
    begin
        Log.Add('EB', Rec, xRec);
    end;

    trigger OnInsert()
    var
        Log: Codeunit "LT XNV Log";
        Setup: Codeunit "LT XNV Setup";
    begin
        Log.Add('E', Rec, xRec);
        if Setup.ValidateInExt() then
            Rec.Validate(Val);
    end;

    trigger OnAfterInsert()
    var
        Log: Codeunit "LT XNV Log";
    begin
        Log.Add('EA', Rec, xRec);
    end;

    procedure ExtInsert()
    var
        N: Record "LT XNV Row";
    begin
        N.Init();
        N.K := 'NEW';
        N.Val := 'buf';
        N.Insert(true);
    end;

    procedure ExtChain()
    var
        Chain: Codeunit "LT XNV Chain";
    begin
        Chain.Step(Rec);
    end;
}

// local object: the second table in the chain host, whose method is called between the extension procedure and the insert.
table 76936 "LT XNV Other"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; K; Code[20]) { }
    }
    keys { key(PK; K) { Clustered = true; } }

    procedure MakeRow()
    var
        Nest: Codeunit "LT XNV Nest";
    begin
        Nest.InsertNew();
    end;
}

// local object: an isolated log of Rec and xRec, used by one test codeunit only.
codeunit 76937 "LT XNV Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];

    procedure Reset()
    begin
        Clear(Lines);
    end;

    procedure Add(Where: Text; R: Record "LT XNV Row"; X: Record "LT XNV Row")
    begin
        Lines.Add(StrSubstNo('%1 R=%2/%3/%4 X=%5/%6/%7', Where, R.K, R.Val, R.Qty, X.K, X.Val, X.Qty));
    end;

    procedure Note(Line: Text)
    begin
        Lines.Add(Line);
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

// local object: arms which host runs the nested insert and which record method the subscriber calls.
codeunit 76938 "LT XNV Setup"
{
    SingleInstance = true;

    var
        Host: Text;
        Touch: Integer;
        InExt: Boolean;

    procedure Reset()
    begin
        Host := '';
        Touch := 0;
        InExt := false;
    end;

    procedure Arm(NewHost: Text)
    begin
        Host := NewHost;
    end;

    procedure Hosting(): Boolean
    begin
        exit(Host <> '');
    end;

    procedure Take(Where: Text): Boolean
    begin
        if Host <> Where then
            exit(false);
        Host := '-';
        exit(true);
    end;

    procedure SetTouch(NewTouch: Integer; NewInExt: Boolean)
    begin
        Touch := NewTouch;
        InExt := NewInExt;
    end;

    procedure TouchMode(): Integer
    begin
        exit(Touch);
    end;

    procedure ValidateInExt(): Boolean
    begin
        exit(InExt);
    end;
}

// local object: the codeunit host of the nested insert.
codeunit 76939 "LT XNV Nest"
{
    procedure InsertNew()
    var
        N: Record "LT XNV Row";
    begin
        N.Init();
        N.K := 'NEW';
        N.Val := 'buf';
        N.Insert(true);
    end;
}

// local object: the middle step of the chain host.
codeunit 76943 "LT XNV Chain"
{
    procedure Step(var Row: Record "LT XNV Row")
    var
        Other: Record "LT XNV Other";
    begin
        Other.MakeRow();
    end;
}

// local object: the subscribers of the table's own integration events.
codeunit 76944 "LT XNV Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XNV Row", 'OnInsertCheck', '', false, false)]
    local procedure OnInsertCheck(var Row: Record "LT XNV Row"; xRow: Record "LT XNV Row")
    var
        Setup: Codeunit "LT XNV Setup";
        Log: Codeunit "LT XNV Log";
        RecId: RecordId;
    begin
        case Setup.TouchMode() of
            1:
                Log.Note('S FieldNo=' + Format(Row.FieldNo(Qty)));
            2:
                Log.Note('S FieldName=' + Row.FieldName(Qty));
            3:
                Log.Note('S FieldCaption=' + Row.FieldCaption(Qty));
            4:
                Log.Note('S TableCaption=' + Row.TableCaption());
            5:
                Log.Note('S TableName=' + Row.TableName());
            6:
                Log.Note('S IsTemporary=' + Format(Row.IsTemporary()));
            7:
                begin
                    RecId := Row.RecordId();
                    Log.Note('S RecordId=' + Format(RecId));
                end;
            8:
                Log.Note('S HasFilter=' + Format(Row.HasFilter()));
            9:
                Log.Note('S GetPosition=' + Row.GetPosition(false));
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT XNV Row", 'OnValidateQty', '', false, false)]
    local procedure OnValidateQty(var Row: Record "LT XNV Row"; xRow: Record "LT XNV Row")
    var
        N: Record "LT XNV Row";
        Setup: Codeunit "LT XNV Setup";
    begin
        if Setup.Take('SUB') then begin
            N.Init();
            N.K := 'NEW';
            N.Val := 'buf';
            N.Insert(true);
        end;
        if Setup.Take('CHAIN') then
            Row.ExtChain();
        if Setup.Take('EXT') then
            Row.ExtInsert();
    end;
}
