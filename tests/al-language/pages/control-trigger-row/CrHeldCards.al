// Fixtures of CrHeldTests.al: card pages C01..C09 and their page extensions.
page 79354 "LT CRH C01"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79355 "LT CRH C02"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79356 "LT CRH C03"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79357 "LT CRH C04"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79358 "LT CRH C05"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79359 "LT CRH C06"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79360 "LT CRH C07"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true; SourceTableView = where(Status = filter('new*'));
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79361 "LT CRH C08"
{
    PageType = Card; SourceTable = "LT CRH Row"; SourceTableTemporary = true; SourceTableView = sorting(Status);
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
page 79362 "LT CRH C09"
{
    PageType = Card; SourceTable = "LT CRH Row";
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.Go(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.Go(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log";
    trigger OnClosePage() var T: Record "LT CRH Row"; S: Text; begin if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnAfterGetRecord() begin end;
}
pageextension 79347 "LT CRH C02 Ext" extends "LT CRH C02" { trigger OnAfterGetCurrRecord() var L: Codeunit "LT CRH Log"; begin L.Add('PC' + Format(Rec."No.") + '=' + Rec.Status); end; }
pageextension 79348 "LT CRH C03 Ext" extends "LT CRH C03" { trigger OnQueryClosePage(CloseAction: Action): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PQ' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end; }
pageextension 79349 "LT CRH C05 Ext" extends "LT CRH C05" { trigger OnModifyRecord(): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end; }
pageextension 79350 "LT CRH C06 Ext" extends "LT CRH C06" { trigger OnModifyRecord(): Boolean var L: Codeunit "LT CRH Log"; begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(false); end; }
