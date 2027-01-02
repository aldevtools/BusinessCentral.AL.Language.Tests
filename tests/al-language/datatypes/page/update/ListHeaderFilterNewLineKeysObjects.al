// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures of the ListHeaderFilterNewLineKeys*Tests.al and ListHeaderFilterNewLineReceiveTests.al files: Lists with
//   DelayedInsert whose header control sets a filter in filter group 2 and calls CurrPage.Update(false), with a
//   primary-key or a secondary-key SourceTableView and with an OnNewRecord that fills the key or not; and a Worksheet
//   on a temporary record that is filtered by header controls and returns a selection.
// local object: the page shape (triggers, keys, header controls, actions, a temporary source) is what is under test.

table 80145 "HFS Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Set"; Code[10]) { }
        field(3; Note; Text[30]) { }
        field(4; Rank; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } key(ByRank; "Set", Rank) { } }
}
page 80153 "HFS Plain"
{
    PageType = List;
    SourceTable = "HFS Row";
    DelayedInsert = true;
    layout { area(Content) {
        group(H) { field(Pick; Pick) { ApplicationArea = All; trigger OnValidate() begin ApplySet(); CurrPage.Update(false); end; } }
        repeater(R) {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Set"; Rec."Set") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Shown; Shown) { ApplicationArea = All; Editable = false; }
        }
    } }
    actions { area(Processing) {
        action(Add) { ApplicationArea = All; trigger OnAction() var X: Record "HFS Row"; begin
            X."No." := 'Z1'; X."Set" := Pick; X.Insert(); X."No." := 'Z2'; X.Insert(); CurrPage.Update(false); end; }
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin end; }
    } }
    trigger OnOpenPage() begin ApplySet(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Set" := Pick; Shown := ''; Log.Add('N;'); end;
    trigger OnAfterGetRecord() begin Shown := 'S' + Rec."No."; Log.Add('G' + Rec."No." + ';'); end;
    var Pick: Code[10]; Shown: Text; Log: Codeunit "HFS Log";
    local procedure ApplySet() begin Rec.FilterGroup(2); Rec.SetRange("Set", Pick); Rec.FilterGroup(0); end;
}
page 80154 "HFS NewKey"
{
    PageType = List;
    SourceTable = "HFS Row";
    DelayedInsert = true;
    layout { area(Content) {
        group(H) { field(Pick; Pick) { ApplicationArea = All; trigger OnValidate() begin ApplySet(); CurrPage.Update(false); end; } }
        repeater(R) {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Set"; Rec."Set") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Shown; Shown) { ApplicationArea = All; Editable = false; }
        }
    } }
    actions { area(Processing) {
        action(Add) { ApplicationArea = All; trigger OnAction() var X: Record "HFS Row"; begin
            X."No." := 'Z1'; X."Set" := Pick; X.Insert(); X."No." := 'Z2'; X.Insert(); CurrPage.Update(false); end; }
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin end; }
    } }
    trigger OnOpenPage() begin ApplySet(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Set" := Pick; Rec."No." := 'B15'; Shown := ''; Log.Add('N;'); end;
    trigger OnAfterGetRecord() begin Shown := 'S' + Rec."No."; Log.Add('G' + Rec."No." + ';'); end;
    var Pick: Code[10]; Shown: Text; Log: Codeunit "HFS Log";
    local procedure ApplySet() begin Rec.FilterGroup(2); Rec.SetRange("Set", Pick); Rec.FilterGroup(0); end;
}
page 80155 "HFS ByRank"
{
    PageType = List;
    SourceTable = "HFS Row";
    DelayedInsert = true;
    SourceTableView = sorting("Set", Rank);
    layout { area(Content) {
        group(H) { field(Pick; Pick) { ApplicationArea = All; trigger OnValidate() begin ApplySet(); CurrPage.Update(false); end; } }
        repeater(R) {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Set"; Rec."Set") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Shown; Shown) { ApplicationArea = All; Editable = false; }
        }
    } }
    actions { area(Processing) {
        action(Add) { ApplicationArea = All; trigger OnAction() var X: Record "HFS Row"; begin
            X."No." := 'Z1'; X."Set" := Pick; X.Insert(); X."No." := 'Z2'; X.Insert(); CurrPage.Update(false); end; }
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin end; }
    } }
    trigger OnOpenPage() begin ApplySet(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Set" := Pick; Shown := ''; Log.Add('N;'); end;
    trigger OnAfterGetRecord() begin Shown := 'S' + Rec."No."; Log.Add('G' + Rec."No." + ';'); end;
    var Pick: Code[10]; Shown: Text; Log: Codeunit "HFS Log";
    local procedure ApplySet() begin Rec.FilterGroup(2); Rec.SetRange("Set", Pick); Rec.FilterGroup(0); end;
}
page 80156 "HFS NewRank"
{
    PageType = List;
    SourceTable = "HFS Row";
    DelayedInsert = true;
    SourceTableView = sorting("Set", Rank);
    layout { area(Content) {
        group(H) { field(Pick; Pick) { ApplicationArea = All; trigger OnValidate() begin ApplySet(); CurrPage.Update(false); end; } }
        repeater(R) {
            field("No."; Rec."No.") { ApplicationArea = All; }
            field("Set"; Rec."Set") { ApplicationArea = All; }
            field(Note; Rec.Note) { ApplicationArea = All; }
            field(Shown; Shown) { ApplicationArea = All; Editable = false; }
        }
    } }
    actions { area(Processing) {
        action(Add) { ApplicationArea = All; trigger OnAction() var X: Record "HFS Row"; begin
            X."No." := 'Z1'; X."Set" := Pick; X.Insert(); X."No." := 'Z2'; X.Insert(); CurrPage.Update(false); end; }
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin end; }
    } }
    trigger OnOpenPage() begin ApplySet(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Set" := Pick; Rec.Rank := 25; Shown := ''; Log.Add('N;'); end;
    trigger OnAfterGetRecord() begin Shown := 'S' + Rec."No."; Log.Add('G' + Rec."No." + ';'); end;
    var Pick: Code[10]; Shown: Text; Log: Codeunit "HFS Log";
    local procedure ApplySet() begin Rec.FilterGroup(2); Rec.SetRange("Set", Pick); Rec.FilterGroup(0); end;
}
// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Take() first.
codeunit 80153 "HFS Log"
{
    SingleInstance = true;
    var L: Text;
    procedure Add(S: Text) begin L += S; end;
    procedure Take() R: Text begin R := L; L := ''; end;
}
table 80146 "HFS Line"
{
    DataClassification = SystemMetadata;

    fields { field(1; Doc; Code[20]) { } field(2; "Line No."; Integer) { } field(3; Item; Code[20]) { } field(4; Due; Date) { } field(5; Vendor; Code[20]) { } }
    keys { key(PK; Doc, "Line No.") { Clustered = true; } }
}
page 80157 "HFS Receive"
{
    PageType = Worksheet; SourceTable = "HFS Line"; SourceTableTemporary = true; InsertAllowed = false; DeleteAllowed = false;
    layout { area(Content) {
        group(H) { field(VendF; VendF) { ApplicationArea = All; Editable = false; } field(DocF; DocF) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; } }
        group(H2) { field(ItemF; ItemF) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; } field(DueF; DueF) { ApplicationArea = All; trigger OnValidate() begin SetFilters(); end; } }
        repeater(R) { field(Sel; LineSelected) { ApplicationArea = All; } field(Doc; Rec.Doc) { ApplicationArea = All; Editable = false; } field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; } }
    } }
    actions { area(Processing) { action(SelectAll) { ApplicationArea = All; trigger OnAction() var T: Record "HFS Line" temporary; begin
        T.Copy(Rec, true); if T.FindSet() then repeat TSel := T; if TSel.Insert() then; until T.Next() = 0; CurrPage.Update(false); end; } } }
    trigger OnOpenPage() begin CurrPage.Editable := true; end;
    trigger OnAfterGetRecord() begin LineSelected := TSel.Get(Rec.Doc, Rec."Line No."); Log.Add('G' + Format(Rec."Line No.") + ';'); end;
    var VendF: Code[20]; DocF: Code[20]; ItemF: Code[20]; DueF: Date; LineSelected: Boolean; VendorIsSet: Boolean; TSel: Record "HFS Line" temporary; Log: Codeunit "HFS Log";
    procedure SetVendor(V: Code[20]) begin VendF := V; VendorIsSet := true; end;
    procedure SetLines(var T: Record "HFS Line" temporary) begin Rec.Copy(T, true); end;
    procedure GetSel(var T: Record "HFS Line" temporary) begin T.Copy(TSel, true); end;
    local procedure SetFilters() begin
        Rec.SetRange(Doc); Rec.SetRange(Item); Rec.SetRange(Due);
        if not VendorIsSet then begin Rec.SetRange(Vendor); if VendF <> '' then Rec.SetRange(Vendor, VendF); end;
        if DocF <> '' then Rec.SetRange(Doc, DocF); if ItemF <> '' then Rec.SetRange(Item, ItemF); if DueF <> 0D then Rec.SetRange(Due, 0D, DueF);
        CurrPage.Update(false); end;
}
