// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-saverecord-method
// Scope: in-scope
// local object: which triggers the ListPart and its host Document declare is what is under test
// Fixtures used: Assert; tables "PXS Line" and "PXS Head", codeunits "PXS Log" and "PXS Helper" (XRecPartRereadCells.al); own
//   pages, page extensions and codeunit 78103 in the id ranges 78103 to 78195 and 78240 to 78258
// Pins (al-runner PR 12290) the xRec a page extension's OnAfterValidate reads, and the page triggers that run, for 27 pairs
//   of a part trigger set and a host trigger set: a new line, the first line and the next line are each given a value.
// BC versions: 27, 28, 29. Measured on 28.5 only.
// Log words: see XRecPartRereadCells.al; also n OnNewRecord, m OnModifyRecord, d OnDeleteRecord of the part, and for the
//   host the upper case letters I, O, G, C, N, S (OnInsertRecord), D and Q (OnQueryClosePage).

// Every part has the same layout. L00 to L23 differ in the triggers they declare.
page 78110 "PXS L00"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
}

page 78111 "PXS L01"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
}

page 78112 "PXS L02"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78113 "PXS L03"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
}

page 78114 "PXS L04"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78115 "PXS L05"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
}

page 78116 "PXS L06"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78117 "PXS L07"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end;
}

page 78118 "PXS L08"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78119 "PXS L09"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78120 "PXS L10"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
}

page 78121 "PXS L11"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
}

page 78122 "PXS L12"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78123 "PXS L13"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
}

page 78240 "PXS L14"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78125 "PXS L15"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78126 "PXS L16"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

page 78127 "PXS L17"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78128 "PXS L18"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); exit(true); end;
}

page 78129 "PXS L19"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
}

page 78130 "PXS L20"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
}

page 78131 "PXS L21"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
}

page 78132 "PXS L22"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); exit(true); end;
}

page 78133 "PXS L23"
{
    PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { trigger OnValidate() begin CurrPage.SaveRecord(); end; } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } field(Qty3; Rec.Qty3) { } } } }
    var Log: Codeunit "PXS Log";
    trigger OnDeleteRecord(): Boolean begin Log.Add('d'); exit(true); end;
}

pageextension 78140 "PXS L00 E" extends "PXS L00" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78141 "PXS L01 E" extends "PXS L01" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78142 "PXS L02 E" extends "PXS L02" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78143 "PXS L03 E" extends "PXS L03" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78144 "PXS L04 E" extends "PXS L04" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78145 "PXS L05 E" extends "PXS L05" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78146 "PXS L06 E" extends "PXS L06" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78147 "PXS L07 E" extends "PXS L07" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78148 "PXS L08 E" extends "PXS L08" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78149 "PXS L09 E" extends "PXS L09" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78150 "PXS L10 E" extends "PXS L10" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78151 "PXS L11 E" extends "PXS L11" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78152 "PXS L12 E" extends "PXS L12" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78153 "PXS L13 E" extends "PXS L13" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78154 "PXS L14 E" extends "PXS L14" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78155 "PXS L15 E" extends "PXS L15" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78156 "PXS L16 E" extends "PXS L16" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78157 "PXS L17 E" extends "PXS L17" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78158 "PXS L18 E" extends "PXS L18" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78159 "PXS L19 E" extends "PXS L19" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78160 "PXS L20 E" extends "PXS L20" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78161 "PXS L21 E" extends "PXS L21" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78162 "PXS L22 E" extends "PXS L22" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 78163 "PXS L23 E" extends "PXS L23" { layout { modify(Qty) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } modify(Qty3) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }

page 78170 "PXS D00" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L00") { SubPageLink = "Doc No." = field("No."); } } } }

page 78171 "PXS D01" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L01") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end; }

page 78172 "PXS D02" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L02") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.Add('G'); end; }

page 78173 "PXS D03" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L03") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end; }

page 78241 "PXS D04" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L04") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78242 "PXS D05" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L05") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end; }

page 78243 "PXS D06" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L06") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('I'); end;
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('S'); exit(true); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78244 "PXS D07" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L07") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('I'); end;
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end; }

page 78245 "PXS D08" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L08") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78246 "PXS D09" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L09") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('I'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end; }

page 78247 "PXS D10" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L10") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('I'); end;
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end; }

page 78248 "PXS D11" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L11") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78182 "PXS D12" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L12") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('I'); end;
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Add('Q'); exit(true); end; }

page 78183 "PXS D13" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L13") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('S'); exit(true); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78249 "PXS D14" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L14") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetRecord() begin Log.Add('G'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end;
    trigger OnQueryClosePage(CloseAction: Action): Boolean begin Log.Add('Q'); exit(true); end; }

page 78250 "PXS D15" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L15") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('S'); exit(true); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78251 "PXS D16" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L16") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('N'); end;
    trigger OnDeleteRecord(): Boolean begin Log.Add('D'); exit(true); end; }

page 78252 "PXS D17" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L17") { SubPageLink = "Doc No." = field("No."); } } } }
page 78253 "PXS D18" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L18") { SubPageLink = "Doc No." = field("No."); } } } }
page 78254 "PXS D19" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L19") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end; }
page 78255 "PXS D20" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L20") { SubPageLink = "Doc No." = field("No."); } } } }
page 78256 "PXS D21" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L21") { SubPageLink = "Doc No." = field("No."); } } } }
page 78257 "PXS D22" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L22") { SubPageLink = "Doc No." = field("No."); } } } }
page 78193 "PXS D23" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L23") { SubPageLink = "Doc No." = field("No."); } } } }
page 78194 "PXS D24" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L10") { SubPageLink = "Doc No." = field("No."); } } } }
page 78195 "PXS D25" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L12") { SubPageLink = "Doc No." = field("No."); } } } }
page 78258 "PXS D26" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS L17") { SubPageLink = "Doc No." = field("No."); } } }
    var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('O'); end;
    trigger OnAfterGetCurrRecord() begin Log.Add('C'); end; }

// Snn: the pair of document "PXS Dnn" and its part. Steps: open; New and Qty (new); First and Qty2 (stored); Next and Qty3
// (next); Close.
// _SetValue asserts the new line's step, what the extension's OnAfterValidate read on the two stored lines, the stored rows
// and the close step. _Navigate asserts every call of opening, of First and its SetValue, and of Next and its SetValue.
codeunit 78103 "PXS Trigger Set Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        H: Codeunit "PXS Helper";
        OP0: Label 'g10<0:000 g20<10:111 g10<20:222 g10<10:111 c10<0:000 = 10:111 20:222', Locked = true;
        OP4: Label 'O o C g10<0:000 g20<10:111 g10<20:222 C = 10:111 20:222', Locked = true;
        OP8: Label 'o G g10<0:000 g20<10:111 g10<20:222 G = 10:111 20:222', Locked = true;
        OP9: Label 'O o g10<0:000 g20<10:111 g10<20:222 g10<10:111 c10<0:000 = 10:111 20:222', Locked = true;
        OP10: Label 'i O o G g10<0:000 g20<10:111 g10<20:222 G = 10:111 20:222', Locked = true;
        OP11: Label 'O o G g10<0:000 g20<10:111 g10<20:222 G = 10:111 20:222', Locked = true;
        OP13: Label 'I i O o G C c10<0:000 G C = 10:111 20:222', Locked = true;
        OP16: Label 'I O o G C G C = 10:111 20:222', Locked = true;
        OP19: Label 'i O G C g10<0:000 g20<10:111 g10<20:222 g10<10:111 c10<0:000 G C = 10:111 20:222', Locked = true;
        OP20: Label 'I i G C c10<0:000 G C = 10:111 20:222', Locked = true;
        OP22: Label 'I O G g10<0:000 g20<10:111 g10<20:222 G = 10:111 20:222', Locked = true;
        OP23: Label 'O G C G C = 10:111 20:222', Locked = true;
        OP24: Label 'I O G C g10<0:000 g20<10:111 g10<20:222 g10<10:111 c10<0:000 G C = 10:111 20:222', Locked = true;
        OP25: Label 'O G C g10<0:000 g20<10:111 g10<20:222 G C = 10:111 20:222', Locked = true;
        OP26: Label 'i O o C g10<0:000 g20<10:111 g10<20:222 g10<10:111 c10<0:000 C = 10:111 20:222', Locked = true;
        OP27: Label 'O C g10<0:000 g20<10:111 g10<20:222 C = 10:111 20:222', Locked = true;
        OP28: Label 'c10<0:000 = 10:111 20:222', Locked = true;
        OP29: Label 'g10<0:000 g20<10:111 g10<20:222 = 10:111 20:222', Locked = true;
        OP31: Label 'O C C = 10:111 20:222', Locked = true;
        OP32: Label 'i = 10:111 20:222', Locked = true;
        OP33: Label '= 10:111 20:222', Locked = true;
        OP35: Label 'O C c10<0:000 C = 10:111 20:222', Locked = true;
        NW1: Label 'n0<20:222 c0<0:000 a15<0:000 = 10:111 15:500 20:222', Locked = true;
        NW5: Label 'n0<20:222 a15<0:000 = 10:111 15:500 20:222', Locked = true;
        NW12: Label 'a15<0:000 = 10:111 15:500 20:222', Locked = true;
        NW21: Label 'c0<0:000 a15<0:000 = 10:111 15:500 20:222', Locked = true;
        ST2: Label 'g10<0:000 g10<10:111 c10<15:500 a10<10:111 g10<10:111 g15<10:171 g20<15:500 g10<20:222 g10<10:171 c10<10:171 = 10:171 15:500 20:222', Locked = true;
        ST6: Label 'g10<0:000 a10<10:111 g10<10:111 g15<10:171 g20<15:500 g10<20:222 = 10:171 15:500 20:222', Locked = true;
        ST14: Label 'c10<15:500 a10<10:111 c10<10:171 = 10:171 15:500 20:222', Locked = true;
        ST17: Label 'a10<10:111 = 10:171 15:500 20:222', Locked = true;
        ST30: Label 'g10<0:000 m10<10:111 a10<10:111 g10<10:111 g15<10:171 g20<15:500 g10<20:222 = 10:171 15:500 20:222', Locked = true;
        ST34: Label 'm10<10:111 a10<10:111 = 10:171 15:500 20:222', Locked = true;
        NX3: Label 'g15<10:171 g15<15:500 c15<10:171 a15<15:500 = 10:171 15:500 20:222', Locked = true;
        NX7: Label 'g15<10:171 a15<15:500 = 10:171 15:500 20:222', Locked = true;
        NX15: Label 'c15<10:171 a15<15:500 = 10:171 15:500 20:222', Locked = true;
        NX18: Label 'a15<15:500 = 10:171 15:500 20:222', Locked = true;
        FirstRead: Label 'a10<10:111 = 10:171 15:500 20:222', Locked = true;
        NextRead: Label 'a15<15:500 = 10:171 15:500 20:222', Locked = true;
        K0: Label '= 10:171 15:508 20:222', Locked = true;
        K1: Label 'm15<15:500 = 10:171 15:508 20:222', Locked = true;
        K2: Label 'Q = 10:171 15:508 20:222', Locked = true;

    local procedure Navigate(ExpectedOpen: Text; ExpectedStored: Text; ExpectedNext: Text)
    begin
        Assert.AreEqual(ExpectedOpen, H.Step('open'), 'open');
        Assert.AreEqual(ExpectedStored, H.Step('stored'), 'First and Qty2.SetValue');
        Assert.AreEqual(ExpectedNext, H.Step('next'), 'Next and Qty3.SetValue');
    end;

    local procedure SetValue(ExpectedNew: Text; ExpectedClose: Text)
    begin
        Assert.AreEqual(ExpectedNew, H.Step('new'), 'New and Qty.SetValue');
        Assert.AreEqual(FirstRead, ExtensionReads(H.Step('stored')), 'xRec of OnAfterValidate on the first line');
        Assert.AreEqual(NextRead, ExtensionReads(H.Step('next')), 'xRec of OnAfterValidate on the next line');
        Assert.AreEqual(ExpectedClose, H.Step('close'), 'Close');
    end;

    // The 'a' words of a step, then its stored rows.
    local procedure ExtensionReads(StepText: Text) Result: Text
    var
        Word: Text;
    begin
        foreach Word in CopyStr(StepText, 1, StrPos(StepText, '=') - 1).Split(' ') do
            if Word.StartsWith('a') then
                Result += Word + ' ';
        Result += CopyStr(StepText, StrPos(StepText, '='));
    end;

    local procedure R00() var Doc: TestPage "PXS D00"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R01() var Doc: TestPage "PXS D01"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R02() var Doc: TestPage "PXS D02"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R03() var Doc: TestPage "PXS D03"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R04() var Doc: TestPage "PXS D04"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R05() var Doc: TestPage "PXS D05"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R06() var Doc: TestPage "PXS D06"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R07() var Doc: TestPage "PXS D07"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R08() var Doc: TestPage "PXS D08"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R09() var Doc: TestPage "PXS D09"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R10() var Doc: TestPage "PXS D10"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R11() var Doc: TestPage "PXS D11"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R12() var Doc: TestPage "PXS D12"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R13() var Doc: TestPage "PXS D13"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R14() var Doc: TestPage "PXS D14"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R15() var Doc: TestPage "PXS D15"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R16() var Doc: TestPage "PXS D16"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R17() var Doc: TestPage "PXS D17"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R18() var Doc: TestPage "PXS D18"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R19() var Doc: TestPage "PXS D19"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R20() var Doc: TestPage "PXS D20"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R21() var Doc: TestPage "PXS D21"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R22() var Doc: TestPage "PXS D22"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R23() var Doc: TestPage "PXS D23"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R24() var Doc: TestPage "PXS D24"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R25() var Doc: TestPage "PXS D25"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;
    local procedure R26() var Doc: TestPage "PXS D26"; begin H.Seed(2); Doc.OpenEdit(); Doc.GoToKey('H1'); H.Note('open');
        Doc.Lines.New(); Doc.Lines.Qty.SetValue(5); H.Note('new'); Doc.Lines.First(); Doc.Lines.Qty2.SetValue(7); H.Note('stored');
        Doc.Lines.Next(); Doc.Lines.Qty3.SetValue(8); H.Note('next'); Doc.Close(); H.Note('close'); end;

    [Test] procedure S00_Navigate() begin R00(); Navigate(OP0, ST2, NX3); end;
    [Test] procedure S00_SetValue() begin R00(); SetValue(NW1, K0); end;
    [Test] procedure S01_Navigate() begin R01(); Navigate(OP4, ST6, NX7); end;
    [Test] procedure S01_SetValue() begin R01(); SetValue(NW5, K0); end;
    [Test] procedure S02_Navigate() begin R02(); Navigate(OP8, ST6, NX7); end;
    [Test] procedure S02_SetValue() begin R02(); SetValue(NW5, K0); end;
    [Test] procedure S03_Navigate() begin R03(); Navigate(OP9, ST2, NX3); end;
    [Test] procedure S03_SetValue() begin R03(); SetValue(NW1, K0); end;
    [Test] procedure S04_Navigate() begin R04(); Navigate(OP10, ST6, NX7); end;
    [Test] procedure S04_SetValue() begin R04(); SetValue(NW5, K0); end;
    [Test] procedure S05_Navigate() begin R05(); Navigate(OP11, ST6, NX7); end;
    [Test] procedure S05_SetValue() begin R05(); SetValue(NW12, K0); end;
    [Test] procedure S06_Navigate() begin R06(); Navigate(OP13, ST14, NX15); end;
    [Test] procedure S06_SetValue() begin R06(); SetValue(NW1, K0); end;
    [Test] procedure S07_Navigate() begin R07(); Navigate(OP16, ST17, NX18); end;
    [Test] procedure S07_SetValue() begin R07(); SetValue(NW12, K0); end;
    [Test] procedure S08_Navigate() begin R08(); Navigate(OP19, ST2, NX3); end;
    [Test] procedure S08_SetValue() begin R08(); SetValue(NW1, K0); end;
    [Test] procedure S09_Navigate() begin R09(); Navigate(OP20, ST14, NX15); end;
    [Test] procedure S09_SetValue() begin R09(); SetValue(NW21, K0); end;
    [Test] procedure S10_Navigate() begin R10(); Navigate(OP22, ST6, NX7); end;
    [Test] procedure S10_SetValue() begin R10(); SetValue(NW12, K0); end;
    [Test] procedure S11_Navigate() begin R11(); Navigate(OP23, ST17, NX18); end;
    [Test] procedure S11_SetValue() begin R11(); SetValue(NW5, K0); end;
    [Test] procedure S12_Navigate() begin R12(); Navigate(OP24, ST2, NX3); end;
    [Test] procedure S12_SetValue() begin R12(); SetValue(NW21, K2); end;
    [Test] procedure S13_Navigate() begin R13(); Navigate(OP25, ST6, NX7); end;
    [Test] procedure S13_SetValue() begin R13(); SetValue(NW5, K0); end;
    [Test] procedure S14_Navigate() begin R14(); Navigate(OP25, ST6, NX7); end;
    [Test] procedure S14_SetValue() begin R14(); SetValue(NW5, K2); end;
    [Test] procedure S15_Navigate() begin R15(); Navigate(OP26, ST2, NX3); end;
    [Test] procedure S15_SetValue() begin R15(); SetValue(NW1, K0); end;
    [Test] procedure S16_Navigate() begin R16(); Navigate(OP27, ST6, NX7); end;
    [Test] procedure S16_SetValue() begin R16(); SetValue(NW12, K0); end;
    [Test] procedure S17_Navigate() begin R17(); Navigate(OP28, ST14, NX15); end;
    [Test] procedure S17_SetValue() begin R17(); SetValue(NW1, K0); end;
    [Test] procedure S18_Navigate() begin R18(); Navigate(OP29, ST30, NX7); end;
    [Test] procedure S18_SetValue() begin R18(); SetValue(NW12, K1); end;
    [Test] procedure S19_Navigate() begin R19(); Navigate(OP31, ST17, NX18); end;
    [Test] procedure S19_SetValue() begin R19(); SetValue(NW12, K0); end;
    [Test] procedure S20_Navigate() begin R20(); Navigate(OP32, ST17, NX18); end;
    [Test] procedure S20_SetValue() begin R20(); SetValue(NW12, K0); end;
    [Test] procedure S21_Navigate() begin R21(); Navigate(OP28, ST14, NX15); end;
    [Test] procedure S21_SetValue() begin R21(); SetValue(NW21, K0); end;
    [Test] procedure S22_Navigate() begin R22(); Navigate(OP33, ST34, NX18); end;
    [Test] procedure S22_SetValue() begin R22(); SetValue(NW12, K1); end;
    [Test] procedure S23_Navigate() begin R23(); Navigate(OP33, ST17, NX18); end;
    [Test] procedure S23_SetValue() begin R23(); SetValue(NW12, K0); end;
    [Test] procedure S24_Navigate() begin R24(); Navigate(OP29, ST6, NX7); end;
    [Test] procedure S24_SetValue() begin R24(); SetValue(NW12, K0); end;
    [Test] procedure S25_Navigate() begin R25(); Navigate(OP0, ST2, NX3); end;
    [Test] procedure S25_SetValue() begin R25(); SetValue(NW21, K0); end;
    [Test] procedure S26_Navigate() begin R26(); Navigate(OP35, ST14, NX15); end;
    [Test] procedure S26_SetValue() begin R26(); SetValue(NW1, K0); end;
}
