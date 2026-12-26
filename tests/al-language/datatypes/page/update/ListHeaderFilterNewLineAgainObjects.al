// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// Fixtures of the ListHeaderFilterNewLineAgain*Tests.al files: Lists with DelayedInsert, header controls whose OnValidate sets, removes or
//   keeps the filter in filter group 2 and calls CurrPage.Update or CurrPage.SaveRecord, and actions that insert rows. The
//   pages differ in their row triggers and their SourceTableView.
// local object: the page shape (row triggers, DelayedInsert, the header controls and the actions) is what is under test.

table 80129 "HFA Row"
{
    DataClassification = SystemMetadata;

    fields { field(1; "No."; Code[20]) { } field(2; Batch; Integer) { } field(4; Rank; Integer) { } }
    keys { key(PK; "No.") { Clustered = true; } key(ByRank; Rank) { } }
}

// singleinstance-shared-on-purpose: pages and tests share this log; each test empties it with Take() first.
codeunit 80119 "HFA Log"
{
    SingleInstance = true;
    var Entries: Text;
    procedure Add(Entry: Text) begin Entries += Entry + ';'; end;
    procedure Take() Result: Text begin Result := Entries; Entries := ''; end;
    procedure AddRow(No: Code[20]; Batch: Integer)
    var Row: Record "HFA Row"; Digits: Integer;
    begin
        Row."No." := No; Row.Batch := Batch; Evaluate(Digits, CopyStr(No, 2)); Row.Rank := -Digits; Row.Insert();
    end;
}

page 80132 "HFA All3"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80133 "HFA RecNew"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80134 "HFA Rec"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80135 "HFA Curr"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80136 "HFA New"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80137 "HFA RecCurr"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80138 "HFA CurrNew"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80139 "HFA Bare"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80140 "HFA All3Rank"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    SourceTableView = sorting(Rank);
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}

page 80141 "HFA RecNewRank"
{
    PageType = List; SourceTable = "HFA Row"; DelayedInsert = true;
    SourceTableView = sorting(Rank);
    layout { area(Content) { group(Header) {
        field(BatchCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(false); Log.Add('v'); end; }
        field(ClearCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Rec.FilterGroup(2); Rec.SetRange(Batch); Rec.FilterGroup(0); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); CurrPage.Update(false); Log.Add('v'); end; }
        field(SaveCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.SaveRecord(); CurrPage.Update(false); Log.Add('v'); end; }
        field(UpdTCtl; BatchFilter) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); FilterRows(); CurrPage.Update(true); Log.Add('v'); end; }
        field(PlainCtl; Plain) { ApplicationArea = All; }
        field(PlainVCtl; Plain) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Log.Add('v'); end; }
    } repeater(Rows) { field(NoCtl; Rec."No.") { ApplicationArea = All; } field(RowBatchCtl; Rec.Batch) { ApplicationArea = All; } } } }
    actions { area(Processing) {
        action(Nothing) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No.");  Log.Add('a:' + Rec."No."); end; }
        action(AddFirst) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.Add('a:' + Rec."No."); end; }
        action(AddFirstUpd) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); CurrPage.Update(false); Log.Add('a:' + Rec."No."); end; }
        action(AddTwo) { ApplicationArea = All; trigger OnAction() begin Log.Add('A:' + Rec."No."); Log.AddRow('A0', BatchFilter); Log.AddRow('A9', BatchFilter); Log.Add('a:' + Rec."No."); end; }
    } }
    trigger OnOpenPage() begin Log.Add('O'); FilterRows(); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Rec.Batch := BatchFilter; Log.Add('W:' + Format(BatchFilter)); end;
    trigger OnAfterGetRecord() begin Log.Add('R:' + Rec."No."); end;
    var Log: Codeunit "HFA Log"; BatchFilter: Integer; Plain: Integer;
    local procedure FilterRows() begin Rec.FilterGroup(2); Rec.SetRange(Batch, BatchFilter); Rec.FilterGroup(0); end;
}
