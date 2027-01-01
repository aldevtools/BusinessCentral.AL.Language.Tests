// Fixtures of CrLastTests.al: pages for moves after a row was only assigned, Last on a card, and a drill-down after
// GoToKey, one with a page extension.
// TX list and CX card that record at Close (ModifyAllowed and InsertAllowed = false); EL a list with an empty OnAfterGetRecord;
// EE the same with an extension that has OnAfterGetCurrRecord.
table 79016 "LT CRF Row" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } }
    trigger OnModify() var L: Codeunit "LT CRF Log"; begin L.Add('TM' + Format("No.") + '=' + Status); end;
}

codeunit 79031 "LT CRF Log"
{
    SingleInstance = true;
    var
        T: Text;
        M: Text;
        Open_: Boolean;
    procedure Start() begin T := ''; M := ''; Open_ := false; ClearLastError(); end;
    procedure Mode(New: Text) begin M := New; end;
    procedure Add(Line: Text) begin T += Line + '|'; end;
    procedure Err() begin if GetLastErrorText() <> '' then Add('E ' + GetLastErrorCode() + ': ' + GetLastErrorText()); ClearLastError(); end;
    procedure Trace(): Text begin exit(T); end;
    procedure IsOpen(): Boolean begin exit(Open_); end;
    procedure SetOpen(New: Boolean) begin Open_ := New; end;
    procedure After_(IsClose: Boolean)
    begin
        if GetLastErrorText() = '~' then begin if IsClose then Open_ := false; end else Add('RAISE ' + GetLastErrorText());
        ClearLastError();
    end;
    procedure Go(var Rec: Record "LT CRF Row") begin Add('t'); if M = '0' then exit; Rec.Status := 'changed'; if M = 'M' then Rec.Modify(true); end;
    procedure Fill(var Rec: Record "LT CRF Row")
    var I: Integer;
    begin
        for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end;
        Rec.FindFirst();
    end;
    procedure Rows(var T_: Record "LT CRF Row")
    var S: Text;
    begin
        T_.Reset(); if T_.FindSet() then repeat S += Format(T_."No.") + '=' + T_.Status + ' '; until T_.Next() = 0; Add('rows ' + S);
    end;
}

page 79450 "LT CRF TX" { PageType = List; SourceTable = "LT CRF Row"; SourceTableTemporary = true; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRF Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRF Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79451 "LT CRF CX" { PageType = Card; SourceTable = "LT CRF Row"; SourceTableTemporary = true; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRF Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRF Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79452 "LT CRF EL" { PageType = List; SourceTable = "LT CRF Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; trigger OnAssistEdit() begin L.Go(Rec); end; trigger OnLookup(var Text: Text): Boolean begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRF Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin end;
    trigger OnClosePage() var T: Record "LT CRF Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79453 "LT CRF EE" { PageType = List; SourceTable = "LT CRF Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRF Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin end;
    trigger OnClosePage() var T: Record "LT CRF Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
pageextension 79352 "LT CRF EE Ext" extends "LT CRF EE" { trigger OnAfterGetCurrRecord() var L: Codeunit "LT CRF Log"; begin L.Add('PC' + Format(Rec."No.") + '=' + Rec.Status); end; }
