// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/currpage/currpage-update-method
// Scope: in-scope
// local object: which object declares a ListPart's page trigger (the part itself or a page extension) is what is under test
// Fixtures used: Assert; own pages and page extensions, and the tables, log and helper of XRecPartRereadCells.al
// Pins (al-runner PR 12290) the same moves and CurrPage.Update(true) as XRecPartRereadCells.al, with each page trigger declared
//   once on the part itself (O*) and once only in a page extension of it (X*). Every part declares OnInit, OnOpenPage and
//   OnFindRecord itself. 0: no further trigger. C, G, M, N, D: OnAfterGetCurrRecord, OnAfterGetRecord, OnModifyRecord,
//   OnNewRecord, OnDeleteRecord. A: those five together. XO: the extension declares OnOpenPage again. YC: OnAfterGetRecord on
//   the part and OnAfterGetCurrRecord in the extension. Every extension also logs xRec in OnAfterValidate of the field.
// _First: the first of three stored rows; _Last: the last one; _New: a new row below the last.
// BC versions: 27, 28, 29. Measured on 28.5 only.
// Log words: the tag, the row's line, '<', xRec's line and ':' xRec's three quantities. Tags: i OnInit, o OnOpenPage,
//   g OnAfterGetRecord, c OnAfterGetCurrRecord, n OnNewRecord, m OnModifyRecord, a the extension's OnAfterValidate,
//   f OnFindRecord with Which. After '=': the stored rows, line:quantities.

page 79400 "PXS O0" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79401 "PXS OC" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end; }

page 79402 "PXS OG" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end; }

page 79403 "PXS OM" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); end; }

page 79404 "PXS ON" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end; }

page 79405 "PXS OD" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnDeleteRecord(): Boolean begin Log.T('d', Rec, xRec); end; }

page 79406 "PXS OA" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.T('d', Rec, xRec); end; }

page 79407 "PXS X0" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79408 "PXS XC" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79409 "PXS XG" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79436 "PXS XM" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79437 "PXS XN" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79438 "PXS XD" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79439 "PXS XA" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79440 "PXS XO" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end; }

page 79441 "PXS YC" { PageType = ListPart; SourceTable = "PXS Line"; AutoSplitKey = true; DelayedInsert = true; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { repeater(R) { field("Line No."; Rec."Line No.") { Editable = false; } field(Qty; Rec.Qty) { } field(Qty3; Rec.Qty3) { } field(Qty2; Rec.Qty2) { trigger OnValidate() begin CurrPage.Update(true); end; } } } }
    var Log: Codeunit "PXS Log";
    trigger OnInit() begin Log.Add('i'); end;
    trigger OnOpenPage() begin Log.Add('o'); end;
    trigger OnFindRecord(Which: Text): Boolean begin Log.Add('f' + Which); exit(Rec.Find(Which)); end;
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end; }

pageextension 79400 "PXS O0 E" extends "PXS O0" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79401 "PXS OC E" extends "PXS OC" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79402 "PXS OG E" extends "PXS OG" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79403 "PXS OM E" extends "PXS OM" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79404 "PXS ON E" extends "PXS ON" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79405 "PXS OD E" extends "PXS OD" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79406 "PXS OA E" extends "PXS OA" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79407 "PXS X0 E" extends "PXS X0" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log"; }
pageextension 79408 "PXS XC E" extends "PXS XC" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end; }
pageextension 79409 "PXS XG E" extends "PXS XG" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end; }
pageextension 79410 "PXS XM E" extends "PXS XM" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); end; }
pageextension 79411 "PXS XN E" extends "PXS XN" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end; }
pageextension 79412 "PXS XD E" extends "PXS XD" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnDeleteRecord(): Boolean begin Log.T('d', Rec, xRec); end; }
pageextension 79413 "PXS XA E" extends "PXS XA" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnAfterGetRecord() begin Log.T('g', Rec, xRec); end;
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end;
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.T('n', Rec, xRec); end;
    trigger OnModifyRecord(): Boolean begin Log.T('m', Rec, xRec); end;
    trigger OnDeleteRecord(): Boolean begin Log.T('d', Rec, xRec); end; }
pageextension 79414 "PXS XO E" extends "PXS XO" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnOpenPage() begin Log.Add('o'); end; }
pageextension 79415 "PXS YC E" extends "PXS YC" { layout { modify(Qty2) { trigger OnAfterValidate() begin Log.T('a', Rec, xRec); end; } } var Log: Codeunit "PXS Log";
    trigger OnAfterGetCurrRecord() begin Log.T('c', Rec, xRec); end; }

page 79420 "PXS DO0" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS O0") { SubPageLink = "Doc No." = field("No."); } } } }
page 79421 "PXS DOC" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS OC") { SubPageLink = "Doc No." = field("No."); } } } }
page 79422 "PXS DOG" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS OG") { SubPageLink = "Doc No." = field("No."); } } } }
page 79423 "PXS DOM" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS OM") { SubPageLink = "Doc No." = field("No."); } } } }
page 79424 "PXS DON" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS ON") { SubPageLink = "Doc No." = field("No."); } } } }
page 79425 "PXS DOD" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS OD") { SubPageLink = "Doc No." = field("No."); } } } }
page 79426 "PXS DOA" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS OA") { SubPageLink = "Doc No." = field("No."); } } } }
page 79427 "PXS DX0" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS X0") { SubPageLink = "Doc No." = field("No."); } } } }
page 79428 "PXS DXC" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XC") { SubPageLink = "Doc No." = field("No."); } } } }
page 79429 "PXS DXG" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XG") { SubPageLink = "Doc No." = field("No."); } } } }
page 79430 "PXS DXM" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XM") { SubPageLink = "Doc No." = field("No."); } } } }
page 79431 "PXS DXN" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XN") { SubPageLink = "Doc No." = field("No."); } } } }
page 79432 "PXS DXD" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XD") { SubPageLink = "Doc No." = field("No."); } } } }
page 79433 "PXS DXA" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XA") { SubPageLink = "Doc No." = field("No."); } } } }
page 79434 "PXS DXO" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS XO") { SubPageLink = "Doc No." = field("No."); } } } }
page 79435 "PXS DYC" { PageType = Document; SourceTable = "PXS Head"; ApplicationArea = All; UsageCategory = None;
    layout { area(Content) { field("No."; Rec."No.") { } part(Lines; "PXS YC") { SubPageLink = "Doc No." = field("No."); } } } }

codeunit 79408 "PXS Ext Trigger Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        H: Codeunit "PXS Helper";
        At1: Label 'i o f=>< = 10:111 20:222 30:333', Locked = true;
        At2: Label 'i o f=>< f= c10<0:000 = 10:111 20:222 30:333', Locked = true;
        At3: Label 'i o f=>< f= c10<0:000 c0<0:000 f= c30<10:111 = 10:111 20:222 30:333', Locked = true;
        At4: Label 'i o f=>< f= c10<0:000 c0<0:000 f= c30<10:111 c0<0:000 = 10:111 20:222 30:333', Locked = true;
        At5: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 = 10:111 20:222 30:333', Locked = true;
        At6: Label 'i o f=>< n0<30:333 = 10:111 20:222 30:333', Locked = true;
        At7: Label 'i o f=>< n0<30:333 n0<30:333 = 10:111 20:222 30:333', Locked = true;
        At8: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 = 10:111 20:222 30:333', Locked = true;
        At9: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 n0<30:333 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 = 10:111 20:222 30:333', Locked = true;
        At10: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 n0<30:333 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 n0<30:333 c0<0:000 = 10:111 20:222 30:333', Locked = true;
        At11: Label 'i o o f=>< = 10:111 20:222 30:333', Locked = true;
        At12: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 = 10:111 20:222 30:333', Locked = true;
        At13: Label 'i o f=>< g10<0:000 g20<10:111 g30<20:222 g10<30:333 f= g10<10:111 c10<0:000 c0<0:000 g30<0:000 f= g30<30:333 c30<10:111 c0<0:000 = 10:111 20:222 30:333', Locked = true;
        Set1: Label 'a10<10:111 f=> = 10:171 20:222 30:333', Locked = true;
        Set2: Label 'a30<30:333 f=> = 10:111 20:222 30:373', Locked = true;
        Set3: Label 'a40<0:000 f=> = 10:111 20:222 30:333 40:070', Locked = true;
        Set4: Label 'a10<10:111 f=> f= c10<10:171 = 10:171 20:222 30:333', Locked = true;
        Set5: Label 'a30<30:333 f=> f= c30<30:373 = 10:111 20:222 30:373', Locked = true;
        Set6: Label 'a40<0:000 f=> f= c40<40:070 = 10:111 20:222 30:333 40:070', Locked = true;
        Set7: Label 'a10<10:111 f=> g10<10:111 g20<10:171 g30<20:222 g10<30:333 = 10:171 20:222 30:333', Locked = true;
        Set8: Label 'g30<0:000 a30<30:333 f=> g30<30:333 g20<30:373 g10<20:222 = 10:111 20:222 30:373', Locked = true;
        Set9: Label 'a40<0:000 f=> g40<0:000 g30<40:070 g20<30:333 g10<20:222 = 10:111 20:222 30:333 40:070', Locked = true;
        Set10: Label 'm10<10:111 a10<10:111 f=> = 10:171 20:222 30:333', Locked = true;
        Set11: Label 'm30<30:333 a30<30:333 f=> = 10:111 20:222 30:373', Locked = true;
        Set12: Label 'm10<10:111 a10<10:111 f=> g10<10:111 g20<10:171 g30<20:222 g10<30:333 f= g10<10:171 c10<10:171 = 10:171 20:222 30:333', Locked = true;
        Set13: Label 'm30<30:333 a30<30:333 f=> g30<30:333 g20<30:373 g10<20:222 g30<10:111 f= g30<30:373 c30<30:373 = 10:111 20:222 30:373', Locked = true;
        Set14: Label 'a40<0:000 f=> g40<0:000 g30<40:070 g20<30:333 g10<20:222 g40<10:111 f= g40<40:070 c40<40:070 = 10:111 20:222 30:333 40:070', Locked = true;
        Set15: Label 'a10<10:111 f=> g10<10:111 g20<10:171 g30<20:222 g10<30:333 f= g10<10:171 c10<10:171 = 10:171 20:222 30:333', Locked = true;
        Set16: Label 'a30<30:333 f=> g30<30:333 g20<30:373 g10<20:222 g30<10:111 f= g30<30:373 c30<30:373 = 10:111 20:222 30:373', Locked = true;
        Close1: Label '= 10:171 20:222 30:333', Locked = true;
        Close2: Label '= 10:111 20:222 30:373', Locked = true;
        Close3: Label '= 10:111 20:222 30:333 40:070', Locked = true;
        Close4: Label 'g30<10:111 = 10:111 20:222 30:373', Locked = true;
        Close5: Label 'g40<10:111 = 10:111 20:222 30:333 40:070', Locked = true;

    [Test] procedure O0_First() begin O0(1); Check(At1, Set1, Close1); end;
    [Test] procedure O0_Last() begin O0(2); Check(At1, Set2, Close2); end;
    [Test] procedure O0_New() begin O0(3); Check(At1, Set3, Close3); end;
    [Test] procedure OC_First() begin OC(1); Check(At2, Set4, Close1); end;
    [Test] procedure OC_Last() begin OC(2); Check(At3, Set5, Close2); end;
    [Test] procedure OC_New() begin OC(3); Check(At4, Set6, Close3); end;
    [Test] procedure OG_First() begin OG(1); Check(At5, Set7, Close1); end;
    [Test] procedure OG_Last() begin OG(2); Check(At5, Set8, Close4); end;
    [Test] procedure OG_New() begin OG(3); Check(At5, Set9, Close5); end;
    [Test] procedure OM_First() begin OM(1); Check(At1, Set10, Close1); end;
    [Test] procedure OM_Last() begin OM(2); Check(At1, Set11, Close2); end;
    [Test] procedure OM_New() begin OM(3); Check(At1, Set3, Close3); end;
    [Test] procedure ON_First() begin ONw(1); Check(At1, Set1, Close1); end;
    [Test] procedure ON_Last() begin ONw(2); Check(At6, Set2, Close2); end;
    [Test] procedure ON_New() begin ONw(3); Check(At7, Set3, Close3); end;
    [Test] procedure OD_First() begin OD(1); Check(At1, Set1, Close1); end;
    [Test] procedure OD_Last() begin OD(2); Check(At1, Set2, Close2); end;
    [Test] procedure OD_New() begin OD(3); Check(At1, Set3, Close3); end;
    [Test] procedure OA_First() begin OA(1); Check(At8, Set12, Close1); end;
    [Test] procedure OA_Last() begin OA(2); Check(At9, Set13, Close2); end;
    [Test] procedure OA_New() begin OA(3); Check(At10, Set14, Close3); end;
    [Test] procedure X0_First() begin X0(1); Check(At1, Set1, Close1); end;
    [Test] procedure X0_Last() begin X0(2); Check(At1, Set2, Close2); end;
    [Test] procedure X0_New() begin X0(3); Check(At1, Set3, Close3); end;
    [Test] procedure XC_First() begin XC(1); Check(At2, Set4, Close1); end;
    [Test] procedure XC_Last() begin XC(2); Check(At3, Set5, Close2); end;
    [Test] procedure XC_New() begin XC(3); Check(At4, Set6, Close3); end;
    [Test] procedure XG_First() begin XG(1); Check(At5, Set7, Close1); end;
    [Test] procedure XG_Last() begin XG(2); Check(At5, Set8, Close4); end;
    [Test] procedure XG_New() begin XG(3); Check(At5, Set9, Close5); end;
    [Test] procedure XM_First() begin XM(1); Check(At1, Set10, Close1); end;
    [Test] procedure XM_Last() begin XM(2); Check(At1, Set11, Close2); end;
    [Test] procedure XM_New() begin XM(3); Check(At1, Set3, Close3); end;
    [Test] procedure XN_First() begin XN(1); Check(At1, Set1, Close1); end;
    [Test] procedure XN_Last() begin XN(2); Check(At6, Set2, Close2); end;
    [Test] procedure XN_New() begin XN(3); Check(At7, Set3, Close3); end;
    [Test] procedure XD_First() begin XD(1); Check(At1, Set1, Close1); end;
    [Test] procedure XD_Last() begin XD(2); Check(At1, Set2, Close2); end;
    [Test] procedure XD_New() begin XD(3); Check(At1, Set3, Close3); end;
    [Test] procedure XA_First() begin XA(1); Check(At8, Set12, Close1); end;
    [Test] procedure XA_Last() begin XA(2); Check(At9, Set13, Close2); end;
    [Test] procedure XA_New() begin XA(3); Check(At10, Set14, Close3); end;
    [Test] procedure XO_First() begin XO(1); Check(At11, Set1, Close1); end;
    [Test] procedure XO_Last() begin XO(2); Check(At11, Set2, Close2); end;
    [Test] procedure XO_New() begin XO(3); Check(At11, Set3, Close3); end;
    [Test] procedure YC_First() begin YC(1); Check(At8, Set15, Close1); end;
    [Test] procedure YC_Last() begin YC(2); Check(At12, Set16, Close2); end;
    [Test] procedure YC_New() begin YC(3); Check(At13, Set14, Close3); end;

    local procedure Check(ExpectedMove: Text; ExpectedSet: Text; ExpectedClose: Text)
    begin
        Assert.AreEqual(ExpectedMove, H.Step('at'), 'open and move to the row');
        Assert.AreEqual(ExpectedSet, H.Step('set'), 'Qty2.SetValue');
        Assert.AreEqual(ExpectedClose, H.Step('close'), 'Close');
    end;

    local procedure O0(K: Integer) var D: TestPage "PXS DO0"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure OC(K: Integer) var D: TestPage "PXS DOC"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure OG(K: Integer) var D: TestPage "PXS DOG"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure OM(K: Integer) var D: TestPage "PXS DOM"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure ONw(K: Integer) var D: TestPage "PXS DON"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure OD(K: Integer) var D: TestPage "PXS DOD"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure OA(K: Integer) var D: TestPage "PXS DOA"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure X0(K: Integer) var D: TestPage "PXS DX0"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XC(K: Integer) var D: TestPage "PXS DXC"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XG(K: Integer) var D: TestPage "PXS DXG"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XM(K: Integer) var D: TestPage "PXS DXM"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XN(K: Integer) var D: TestPage "PXS DXN"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XD(K: Integer) var D: TestPage "PXS DXD"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XA(K: Integer) var D: TestPage "PXS DXA"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure XO(K: Integer) var D: TestPage "PXS DXO"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
    local procedure YC(K: Integer) var D: TestPage "PXS DYC"; begin H.Seed(3); D.OpenEdit(); D.GoToKey('H1');
        if K = 1 then D.Lines.First() else D.Lines.Last(); if K = 3 then D.Lines.New(); H.Note('at'); D.Lines.Qty2.SetValue(7); H.Note('set'); D.Close(); H.Note('close'); end;
}
