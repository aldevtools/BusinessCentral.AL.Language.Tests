// Fixtures of CrHeldTests.al: pages over a table with a Blob field (B0..B8) and pages over extended tables (X1..X3).
page 79363 "LT CRH B0"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() var S: OutStream; begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); if L.Mode() = 'BC' then begin Rec.Data.CreateOutStream(S); S.WriteText('seed'); end; Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79364 "LT CRH B1"
{
    PageType = Card; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79365 "LT CRH B2"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79366 "LT CRH B3"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79367 "LT CRH B4"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log";
    trigger OnClosePage() var T: Record "LT CRH Blob Row"; S: Text; begin if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79368 "LT CRH B5"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
    trigger OnModifyRecord(): Boolean begin L.Add('PM' + Format(Rec."No.") + '=' + Rec.Status); exit(true); end;
}
page 79369 "LT CRH B6"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } part(Sub; "LT CRH Part") { } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH Blob Row" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79370 "LT CRH B7"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoBlob(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log";
    trigger OnClosePage() var T: Record "LT CRH Blob Row"; S: Text; begin if T.FindSet() then repeat T.CalcFields(Data); S += Format(T."No.") + '=' + T.Status + '/' + Format(T.Data.Length()) + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79371 "LT CRH B8"
{
    PageType = List; SourceTable = "LT CRH Blob Row"; SourceTableTemporary = true; Editable = false; ModifyAllowed = false;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoBlob(Rec); end; } } } }
    var W: Codeunit "LT CRH Work"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Clear(Rec.Data); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; end;
}
page 79372 "LT CRH Part"
{
    PageType = ListPart; SourceTable = "LT CRH Plain"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } } } }
}
page 79373 "LT CRH X1L"
{
    PageType = List; SourceTable = "LT CRH X1"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX1(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX1(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X1" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79374 "LT CRH X2L"
{
    PageType = List; SourceTable = "LT CRH X2"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX2(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX2(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X2" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79375 "LT CRH X3L"
{
    PageType = List; SourceTable = "LT CRH X3"; SourceTableTemporary = true;
    layout { area(Content) { repeater(R) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX3(Rec); end; } } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX3(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X3" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79376 "LT CRH X1C"
{
    PageType = Card; SourceTable = "LT CRH X1"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX1(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX1(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X1" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79377 "LT CRH X2C"
{
    PageType = Card; SourceTable = "LT CRH X2"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX2(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX2(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X2" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
page 79378 "LT CRH X3C"
{
    PageType = Card; SourceTable = "LT CRH X3"; SourceTableTemporary = true;
    layout { area(Content) { field(No; Rec."No.") { } field(Status; Rec.Status) { } field(DD; 'dd') { trigger OnDrillDown() begin W.GoX3(Rec); end; } } }
    actions { area(Processing) { action(X) { trigger OnAction() begin W.GoX3(Rec); end; } action(NOP) { } } }
    var W: Codeunit "LT CRH Work"; L: Codeunit "LT CRH Log"; I: Integer;
    trigger OnOpenPage() begin for I := 1 to 3 do begin Rec.Init(); Rec."No." := I; Rec.Status := 'new' + Format(I); Rec.Insert(); end; Rec.FindFirst(); end;
    trigger OnClosePage() var T: Record "LT CRH X3" temporary; S: Text; begin T.Copy(Rec, true); T.Reset(); if T.FindSet() then repeat S += Format(T."No.") + '=' + T.Status + ' '; until T.Next() = 0; L.Add('rows ' + S); end;
}
