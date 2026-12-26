// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/session/session-bindsubscription-method
// Scope: in-scope
// Fixtures used: none (own objects only). Objects of the xRec manual-binding probe (al-runner issue 6924); the tests are the
//   XRecManualBind*Tests.al files next to this one.
// local object: ids 78140-78148 and the "XMB " names were free on master and in every open pull request when written.
// Table "XMB Row" raises its table events and three integration events from table procedures (Rec and xRec handed var/var,
//   var/by value, by value/by value, plus an Integer by value and one var). "XMB Log" holds one line per subscriber or trigger
//   call. Every subscriber logs Rec (Fld|Mark) and, where the event has it, xRec, then appends its tag and event to Rec.Mark and
//   to xRec.Mark (xRec with a leading x), adds 10 to the by-value Integer and 100 to the var Integer.
// Subscribers: "XMB Static Sub" (StaticAutomatic, tag S, acts only on Mode S), "XMB Static SI Sub" (StaticAutomatic +
//   SingleInstance, tag SS, Mode T), "XMB Manual Sub" (Manual, tag M plus the instance id), "XMB Manual SI Sub" (Manual +
//   SingleInstance, tag I). The manual ones act on every row while bound; only the XMB tests bind them.
// Field names have more than one letter on purpose: a validate subscriber on a one-letter field never runs (see the note on
//   "LT CL One Letter Subs" in events/eventsubscriber/ClEventObjects.al).
// BC versions: 27, 28, 29


table 78140 "XMB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Mode; Code[10]) { }
        field(3; Fld; Text[30])
        {
            trigger OnValidate()
            begin
                Lg.Add('T VAL rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
            end;
        }
        field(4; Mark; Text[250]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    var
        Lg: Codeunit "XMB Logger";

    trigger OnInsert()
    begin
        Lg.Add('T INS rec=' + Lg.R(Rec));
    end;

    trigger OnModify()
    begin
        Lg.Add('T MOD rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec));
    end;

    procedure RaiseVV(ByValN: Integer; var VarN: Integer)
    begin
        Lg.Add('P pre rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec));
        OnXmbRaiseVV(Rec, xRec, ByValN, VarN);
        Lg.Add('P post rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' n=' + Format(ByValN) + '/' + Format(VarN));
    end;

    procedure RaiseVX(ByValN: Integer; var VarN: Integer)
    begin
        Lg.Add('P pre rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec));
        OnXmbRaiseVX(Rec, xRec, ByValN, VarN);
        Lg.Add('P post rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' n=' + Format(ByValN) + '/' + Format(VarN));
    end;

    procedure RaiseXX(ByValN: Integer; var VarN: Integer)
    begin
        Lg.Add('P pre rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec));
        OnXmbRaiseXX(Rec, xRec, ByValN, VarN);
        Lg.Add('P post rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' n=' + Format(ByValN) + '/' + Format(VarN));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbRaiseVV(var XmbRow: Record "XMB Row"; var xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbRaiseVX(var XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    begin
    end;

    [IntegrationEvent(false, false)]
    local procedure OnXmbRaiseXX(XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    begin
    end;
}

table 78141 "XMB Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}

// Writes one log row per call (no state, so every test codeunit may use it).
codeunit 78142 "XMB Logger"
{
    procedure Add(Line: Text)
    var
        L: Record "XMB Log";
        N: Integer;
    begin
        if L.FindLast() then
            N := L."Entry No.";
        L.Init();
        L."Entry No." := N + 1;
        L.Line := CopyStr(Line, 1, MaxStrLen(L.Line));
        L.Insert();
    end;

    procedure R(X: Record "XMB Row"): Text
    begin
        exit(X.Fld + '|' + X.Mark);
    end;
}

// Static subscriber: acts only on rows with Mode S (so it stays silent in the manual-binding tests).
codeunit 78143 "XMB Static Sub"
{
    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' BI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'S' + 'BI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' AI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'S' + 'AI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' BM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'S' + 'BM;';
        xRec.Mark := xRec.Mark + 'x' + 'S' + 'BM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' AM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'S' + 'AM;';
        xRec.Mark := xRec.Mark + 'x' + 'S' + 'AM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeValidateEvent', 'Fld', false, false)]
    local procedure BV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' BV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'S' + 'BV;';
        xRec.Mark := xRec.Mark + 'x' + 'S' + 'BV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterValidateEvent', 'Fld', false, false)]
    local procedure AV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'S') then
            exit;
        Lg.Add('S' + ' AV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'S' + 'AV;';
        xRec.Mark := xRec.Mark + 'x' + 'S' + 'AV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVV', '', false, false)]
    local procedure RVV(var XmbRow: Record "XMB Row"; var xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' RVV rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'S' + 'RVV;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'S' + 'RVV;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVX', '', false, false)]
    local procedure RVX(var XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' RVX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'S' + 'RVX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'S' + 'RVX;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseXX', '', false, false)]
    local procedure RXX(XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'S') then
            exit;
        Lg.Add('S' + ' RXX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'S' + 'RXX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'S' + 'RXX;';
        ByValN += 10;
        VarN += 100;
    end;
}

// Static SingleInstance subscriber: acts only on rows with Mode T.
codeunit 78148 "XMB Static SI Sub"
{
    SingleInstance = true;

    var
        FireCount: Integer;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' BI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'SS' + 'BI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' AI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'SS' + 'AI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' BM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'SS' + 'BM;';
        xRec.Mark := xRec.Mark + 'x' + 'SS' + 'BM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' AM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'SS' + 'AM;';
        xRec.Mark := xRec.Mark + 'x' + 'SS' + 'AM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeValidateEvent', 'Fld', false, false)]
    local procedure BV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' BV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'SS' + 'BV;';
        xRec.Mark := xRec.Mark + 'x' + 'SS' + 'BV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterValidateEvent', 'Fld', false, false)]
    local procedure AV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (Rec.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' AV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'SS' + 'AV;';
        xRec.Mark := xRec.Mark + 'x' + 'SS' + 'AV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVV', '', false, false)]
    local procedure RVV(var XmbRow: Record "XMB Row"; var xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' RVV rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'SS' + 'RVV;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'SS' + 'RVV;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVX', '', false, false)]
    local procedure RVX(var XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' RVX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'SS' + 'RVX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'SS' + 'RVX;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseXX', '', false, false)]
    local procedure RXX(XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        if not (XmbRow.Mode = 'T') then
            exit;
        FireCount += 1;
        Lg.Add('SS' + ' RXX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'SS' + 'RXX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'SS' + 'RXX;';
        ByValN += 10;
        VarN += 100;
    end;
}

// Manual subscriber (not SingleInstance). Its tag is M plus the id the test gives the instance.
codeunit 78144 "XMB Manual Sub"
{
    EventSubscriberInstance = Manual;

    var
        Id: Text;
        FireCount: Integer;

    procedure SetId(NewId: Text)
    begin
        Id := NewId;
    end;

    procedure Fired(): Integer
    begin
        exit(FireCount);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' BI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'M' + Id + 'BI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' AI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'M' + Id + 'AI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' BM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'M' + Id + 'BM;';
        xRec.Mark := xRec.Mark + 'x' + 'M' + Id + 'BM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' AM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'M' + Id + 'AM;';
        xRec.Mark := xRec.Mark + 'x' + 'M' + Id + 'AM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeValidateEvent', 'Fld', false, false)]
    local procedure BV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' BV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'M' + Id + 'BV;';
        xRec.Mark := xRec.Mark + 'x' + 'M' + Id + 'BV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterValidateEvent', 'Fld', false, false)]
    local procedure AV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' AV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'M' + Id + 'AV;';
        xRec.Mark := xRec.Mark + 'x' + 'M' + Id + 'AV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVV', '', false, false)]
    local procedure RVV(var XmbRow: Record "XMB Row"; var xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' RVV rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'RVV;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'M' + Id + 'RVV;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVX', '', false, false)]
    local procedure RVX(var XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' RVX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'RVX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'M' + Id + 'RVX;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseXX', '', false, false)]
    local procedure RXX(XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('M' + Id + ' RXX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'M' + Id + 'RXX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'M' + Id + 'RXX;';
        ByValN += 10;
        VarN += 100;
    end;
}

// Manual SingleInstance subscriber. Tag I.
codeunit 78145 "XMB Manual SI Sub"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    var
        FireCount: Integer;

    procedure Reset()
    begin
        FireCount := 0;
    end;

    procedure Fired(): Integer
    begin
        exit(FireCount);
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeInsertEvent', '', false, false)]
    local procedure BI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' BI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'I' + 'BI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterInsertEvent', '', false, false)]
    local procedure AI(var Rec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' AI rec=' + Lg.R(Rec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'I' + 'AI;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeModifyEvent', '', false, false)]
    local procedure BM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' BM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'I' + 'BM;';
        xRec.Mark := xRec.Mark + 'x' + 'I' + 'BM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterModifyEvent', '', false, false)]
    local procedure AM(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; RunTrigger: Boolean)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' AM rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' rt=' + Format(RunTrigger));
        Rec.Mark := Rec.Mark + 'I' + 'AM;';
        xRec.Mark := xRec.Mark + 'x' + 'I' + 'AM;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnBeforeValidateEvent', 'Fld', false, false)]
    local procedure BV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' BV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'I' + 'BV;';
        xRec.Mark := xRec.Mark + 'x' + 'I' + 'BV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnAfterValidateEvent', 'Fld', false, false)]
    local procedure AV(var Rec: Record "XMB Row"; var xRec: Record "XMB Row"; CurrFieldNo: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' AV rec=' + Lg.R(Rec) + ' x=' + Lg.R(xRec) + ' cfn=' + Format(CurrFieldNo));
        Rec.Mark := Rec.Mark + 'I' + 'AV;';
        xRec.Mark := xRec.Mark + 'x' + 'I' + 'AV;';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVV', '', false, false)]
    local procedure RVV(var XmbRow: Record "XMB Row"; var xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' RVV rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'I' + 'RVV;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'I' + 'RVV;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseVX', '', false, false)]
    local procedure RVX(var XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' RVX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'I' + 'RVX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'I' + 'RVX;';
        ByValN += 10;
        VarN += 100;
    end;

    [EventSubscriber(ObjectType::Table, Database::"XMB Row", 'OnXmbRaiseXX', '', false, false)]
    local procedure RXX(XmbRow: Record "XMB Row"; xXmbRow: Record "XMB Row"; ByValN: Integer; var VarN: Integer)
    var
        Lg: Codeunit "XMB Logger";
    begin
        FireCount += 1;
        Lg.Add('I' + ' RXX rec=' + Lg.R(XmbRow) + ' x=' + Lg.R(xXmbRow) + ' n=' + Format(ByValN) + '/' + Format(VarN));
        XmbRow.Mark := XmbRow.Mark + 'I' + 'RXX;';
        xXmbRow.Mark := xXmbRow.Mark + 'x' + 'I' + 'RXX;';
        ByValN += 10;
        VarN += 100;
    end;
}

// Binds "XMB Manual Sub" from another codeunit: a local variable, the caller's variable, or a global one.
codeunit 78146 "XMB Bind Helper"
{
    var
        GSub: Codeunit "XMB Manual Sub";

    procedure BindLocal()
    var
        Sub: Codeunit "XMB Manual Sub";
    begin
        BindSubscription(Sub);
    end;

    procedure BindVar(var Sub: Codeunit "XMB Manual Sub")
    begin
        BindSubscription(Sub);
    end;

    procedure BindGlobal()
    begin
        BindSubscription(GSub);
    end;

    procedure GlobalFired(): Integer
    begin
        exit(GSub.Fired());
    end;
}

// Binds "XMB Manual SI Sub" through a local variable of another codeunit.
codeunit 78147 "XMB SI Bind Helper"
{
    procedure BindLocal()
    var
        Sub: Codeunit "XMB Manual SI Sub";
    begin
        BindSubscription(Sub);
    end;
}
