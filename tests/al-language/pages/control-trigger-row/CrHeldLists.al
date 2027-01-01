// Fixtures of CrHeldTests.al: list pages L01..L12 and their page extensions, one page property or trigger apart.
page 79342 "LT CRH L01"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); if L.Mode() in ['SR', 'MR'] then CurrPage.SaveRecord(); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79343 "LT CRH L02"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79344 "LT CRH L03"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79345 "LT CRH L04"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79346 "LT CRH L05"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79347 "LT CRH L06"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79348 "LT CRH L07"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true; SourceTableView = where(Status = filter('new*'));
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79349 "LT CRH L08"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true; SourceTableView = sorting(Status);
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79350 "LT CRH L09"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { trigger OnAction() begin end; } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79351 "LT CRH L10"
{
    PageType = List; SourceTable = "LT CRH Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79352 "LT CRH L11"
{
    PageType = List; SourceTable = "LT CRH Row";
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); if L.Mode() in ['SR', 'MR'] then CurrPage.SaveRecord(); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log";
    trigger OnClosePage() var T: Record "LT CRH Row"; S: Text; begin if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79353 "LT CRH L12"
{
    PageType = List; SourceTable = "LT CRH Plain"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoPlain(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoPlain(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Plain" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
pageextension 79342 "LT CRH L02 Ext" extends "LT CRH L02" { trigger OnAfterGetCurrRecord() var L: Codeunit "LT CRH Log"; begin L.Add('PC' + Format(Rec."No.") + '=' + Rec.Status); end; }
pageextension 79343 "LT CRH L03 Ext" extends "LT CRH L03" { trigger OnQueryClosePage(CloseAction: Action): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PQ' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end; }
pageextension 79344 "LT CRH L05 Ext" extends "LT CRH L05" { trigger OnModifyRecord(): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end; }
pageextension 79345 "LT CRH L06 Ext" extends "LT CRH L06" { trigger OnModifyRecord(): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(false); end; }
pageextension 79346 "LT CRH L10 Ext" extends "LT CRH L10" { trigger OnModifyRecord(): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end; }
