// Fixtures of CrEdgeTests.al: list and card pages whose OnAfterGetRecord has code (it writes g<no>), over temporary
// and database tables, plus a page whose save the table refuses and one with a page extension.
// First letter: G temporary list with code in OnAfterGetRecord, T temporary list without it, D list over the database table without it,
// F list over the database table with it, C temporary card, B card over the database table, Q table without Modify code.
// Second letter: S saves (ModifyAllowed default), R refuses (ModifyAllowed = false), X records at Close (also InsertAllowed = false).
table 79014 "LT CRE Row" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } }
    trigger OnModify() var L: Codeunit "LT CRE Log"; begin L.Add('TM' + Format("No.") + '=' + Status); end;
}
table 79015 "LT CRE Quiet" { fields { field(1; "No."; Integer) { } field(2; Status; Text[30]) { } } keys { key(PK; "No.") { } } }

codeunit 79029 "LT CRE Log"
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
    procedure Go(var Rec: Record "LT CRE Row") begin Add('t'); if M = '0' then exit; Rec.Status := 'changed'; if M = 'M' then Rec.Modify(true); end;
    procedure GoQ(var Rec: Record "LT CRE Quiet") begin Add('t'); if M = '0' then exit; Rec.Status := 'changed'; if M = 'M' then Rec.Modify(true); end;
    procedure Fill(var Rec: Record "LT CRE Row")
    var I: Integer;
    begin
        for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end;
        Rec.FindFirst();
    end;
    procedure FillQ(var Rec: Record "LT CRE Quiet")
    var I: Integer;
    begin
        for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end;
        Rec.FindFirst();
    end;
    procedure FillDb()
    var R: Record "LT CRE Row";
    begin
        R.DeleteAll(); Fill(R);
    end;
    procedure Rows(var T_: Record "LT CRE Row")
    var S: Text;
    begin
        T_.Reset(); if T_.FindSet() then repeat S += Format(T_."No.") + '=' + T_.Status + ' '; until T_.Next() = 0; Add('rows ' + S);
    end;
    procedure RowsQ(var T_: Record "LT CRE Quiet")
    var S: Text;
    begin
        T_.Reset(); if T_.FindSet() then repeat S += Format(T_."No.") + '=' + T_.Status + ' '; until T_.Next() = 0; Add('rows ' + S);
    end;
}

page 79379 "LT CRE GS" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; V) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log"; V: Text;
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin V := 'v' + Rec.Status; L.Add('g' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79380 "LT CRE GR" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; V) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log"; V: Text;
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin V := 'v' + Rec.Status; L.Add('g' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79381 "LT CRE GX" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; V) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log"; V: Text;
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnAfterGetRecord() begin V := 'v' + Rec.Status; L.Add('g' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79382 "LT CRE TS" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { trigger OnAssistEdit() begin L.Go(Rec); end; trigger OnLookup(var Text: Text): Boolean begin L.Go(Rec); end; } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79383 "LT CRE TX" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79384 "LT CRE DS" { PageType = List; SourceTable = "LT CRE Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnClosePage() var T: Record "LT CRE Row"; begin L.Rows(T); end; }
page 79385 "LT CRE DR" { PageType = List; SourceTable = "LT CRE Row"; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnClosePage() var T: Record "LT CRE Row"; begin L.Rows(T); end; }
page 79386 "LT CRE DX" { PageType = List; SourceTable = "LT CRE Row"; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnClosePage() var T: Record "LT CRE Row"; begin L.Rows(T); end; }
page 79387 "LT CRE FS" { PageType = List; SourceTable = "LT CRE Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; V) { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log"; V: Text;
    trigger OnAfterGetRecord() begin V := 'v' + Rec.Status; L.Add('g' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRE Row"; begin L.Rows(T); end; }
page 79388 "LT CRE CX" { PageType = Card; SourceTable = "LT CRE Row"; SourceTableTemporary = true; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79389 "LT CRE CS" { PageType = Card; SourceTable = "LT CRE Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
page 79390 "LT CRE BX" { PageType = Card; SourceTable = "LT CRE Row"; ModifyAllowed = false; InsertAllowed = false;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnClosePage() var T: Record "LT CRE Row"; begin L.Rows(T); end; }
page 79391 "LT CRE QR" { PageType = Card; SourceTable = "LT CRE Quiet"; SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.GoQ(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.FillQ(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Quiet" temporary; begin T.Copy(Rec, true); L.RowsQ(T); end; }
page 79392 "LT CRE QS" { PageType = List; SourceTable = "LT CRE Quiet"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; V) { } field(DD; 'dd') { trigger OnDrillDown() begin L.GoQ(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log"; V: Text;
    trigger OnOpenPage() begin L.FillQ(Rec); end;
    trigger OnAfterGetRecord() begin V := 'v' + Rec.Status; L.Add('g' + Format(Rec."No.")); end;
    trigger OnClosePage() var T: Record "LT CRE Quiet" temporary; begin T.Copy(Rec, true); L.RowsQ(T); end; }
page 79393 "LT CRE ES" { PageType = List; SourceTable = "LT CRE Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(V; '') { } field(DD; 'dd') { trigger OnDrillDown() begin L.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin L.Add('x' + Rec.Status); end; } } }
    var L: Codeunit "LT CRE Log";
    trigger OnOpenPage() begin L.Fill(Rec); end;
    trigger OnClosePage() var T: Record "LT CRE Row" temporary; begin T.Copy(Rec, true); L.Rows(T); end; }
pageextension 79351 "LT CRE ES Ext" extends "LT CRE ES" { trigger OnAfterGetCurrRecord() var L: Codeunit "LT CRE Log"; begin L.Add('PC' + Format(Rec."No.") + '=' + Rec.Status); end; }
