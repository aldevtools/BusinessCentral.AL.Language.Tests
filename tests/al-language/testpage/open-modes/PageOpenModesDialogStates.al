// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test (their properties, triggers and extensions are what each cell measures) and their table.
// Probe (al-runner issue 10776): the state of a StandardDialog or NavigatePage over a source table on every route that opens
// it (TestPage OpenNew, OpenEdit, OpenView, Page.Run under Trap, RunModal under a handler, an action with RunPageMode Create),
// over a view with and without a row. A cell name is <view>_<route>_<page>. Each test collects what it sees into one text and
// asserts it once. Measured equal on BC 27.5, 28.5 and 29.0 for most cells (CI confirms the rest). Not asserted: a TestField in OnNewRecord outside RunModal, where
// BC ends the test with a FormAbortException that no TryFunction catches.

table 76402 "PAG OMs Row"
{
    fields { field(1; "No."; Code[20]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
codeunit 76406 "PAG OMs Count"
{
    SingleInstance = true;
    var N: Integer;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure Reset() begin N := 0; end;
}
page 76600 "PAG OMs Sub"
{
    PageType = ListPart; ApplicationArea = All; SourceTable = "PAG OMs Row";
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } } } }
}
page 76601 "PAG OMs ErrTDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76602 "PAG OMs ErrTCapDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap ErrTDlg';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76603 "PAG OMs ErrEDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error(''); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76604 "PAG OMs ErrECapDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap ErrEDlg';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error(''); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76605 "PAG OMs TfDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76606 "PAG OMs TfCapDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap TfDlg';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76607 "PAG OMs ErrTInsOffDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76608 "PAG OMs ErrTModOffDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76609 "PAG OMs ErrTRoDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76610 "PAG OMs SubDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76611 "PAG OMs XErrDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
pageextension 76406 "PAG OMs XErrDlg E" extends "PAG OMs XErrDlg" { trigger OnNewRecord(BelowxRec: Boolean) begin Error('ext boom'); end; }
page 76612 "PAG OMs StvDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    SourceTableView = where(Name = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76613 "PAG OMs FltDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    trigger OnOpenPage() begin Rec.SetRange(Name, 'ZZZ'); end;
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76614 "PAG OMs TmpDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    SourceTableTemporary = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76615 "PAG OMs PartDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } } part(Lines; "PAG OMs Sub") { ApplicationArea = All; SubPageLink = "No." = field("No."); } } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76616 "PAG OMs DelDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    DelayedInsert = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76617 "PAG OMs RepDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76618 "PAG OMs XFDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
pageextension 76407 "PAG OMs XFDlg E" extends "PAG OMs XFDlg" { Editable = true; }
page 76619 "PAG OMs Dlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76620 "PAG OMs InsOffDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76621 "PAG OMs ModOffDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76622 "PAG OMs RoDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76623 "PAG OMs ErrTNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76624 "PAG OMs ErrTCapNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap ErrTNav';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76625 "PAG OMs ErrENav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error(''); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76626 "PAG OMs ErrECapNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap ErrENav';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error(''); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76627 "PAG OMs TfNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76628 "PAG OMs TfCapNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap TfNav';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76629 "PAG OMs ErrTInsOffNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76630 "PAG OMs ErrTModOffNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76631 "PAG OMs ErrTRoNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76632 "PAG OMs SubNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76633 "PAG OMs XErrNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
pageextension 76408 "PAG OMs XErrNav E" extends "PAG OMs XErrNav" { trigger OnNewRecord(BelowxRec: Boolean) begin Error('ext boom'); end; }
page 76634 "PAG OMs StvNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    SourceTableView = where(Name = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76635 "PAG OMs FltNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    trigger OnOpenPage() begin Rec.SetRange(Name, 'ZZZ'); end;
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76636 "PAG OMs TmpNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    SourceTableTemporary = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76637 "PAG OMs PartNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } } part(Lines; "PAG OMs Sub") { ApplicationArea = All; SubPageLink = "No." = field("No."); } } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76638 "PAG OMs DelNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    DelayedInsert = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76639 "PAG OMs RepNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76640 "PAG OMs XFNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
pageextension 76409 "PAG OMs XFNav E" extends "PAG OMs XFNav" { Editable = true; }
page 76641 "PAG OMs Nav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76642 "PAG OMs InsOffNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76643 "PAG OMs ModOffNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76644 "PAG OMs RoNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; } }  } }
    trigger OnNewRecord(BelowxRec: Boolean) begin Cnt.Add(); Note := 'NEW';  end;
    
    var Note: Text[30]; Cnt: Codeunit "PAG OMs Count";
}
page 76645 "PAG OMs Launch"
{
    PageType = Card; ApplicationArea = All;
    layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(ADlg) { ApplicationArea = All; RunObject = page "PAG OMs Dlg"; RunPageMode = Create; } action(AInsOffDlg) { ApplicationArea = All; RunObject = page "PAG OMs InsOffDlg"; RunPageMode = Create; } action(AModOffDlg) { ApplicationArea = All; RunObject = page "PAG OMs ModOffDlg"; RunPageMode = Create; } action(ARoDlg) { ApplicationArea = All; RunObject = page "PAG OMs RoDlg"; RunPageMode = Create; } action(AXFDlg) { ApplicationArea = All; RunObject = page "PAG OMs XFDlg"; RunPageMode = Create; } action(ANav) { ApplicationArea = All; RunObject = page "PAG OMs Nav"; RunPageMode = Create; } action(AInsOffNav) { ApplicationArea = All; RunObject = page "PAG OMs InsOffNav"; RunPageMode = Create; } action(AModOffNav) { ApplicationArea = All; RunObject = page "PAG OMs ModOffNav"; RunPageMode = Create; } action(ARoNav) { ApplicationArea = All; RunObject = page "PAG OMs RoNav"; RunPageMode = Create; } action(AXFNav) { ApplicationArea = All; RunObject = page "PAG OMs XFNav"; RunPageMode = Create; } } }
    var X: Integer;
}
codeunit 76405 "PAG OMs DialogStates"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Saw: Text; Cnt: Codeunit "PAG OMs Count";
    local procedure Clean()
    var Row: Record "PAG OMs Row";
    begin
        Saw := ''; Row.DeleteAll(); Commit(); Cnt.Reset(); ClearLastError();
    end;
    local procedure Init()
    var Row: Record "PAG OMs Row";
    begin
        Clean(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert(); Row."No." := 'R2'; Row.Name := 'Second'; Row.Insert(); Commit();
    end;
    local procedure InitZ()
    var Row: Record "PAG OMs Row";
    begin
        Init(); Row."No." := 'R3'; Row.Name := 'ZZZ'; Row.Insert(); Commit();
    end;
    local procedure S(What: Text; Value: Variant) begin Saw += What + '=' + Format(Value) + ';'; end;
    local procedure E(What: Text) begin Saw += What + '=ERR[' + GetLastErrorText() + '];'; end;
    [Test]
    procedure Empty_OpenNew_ErrTDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTDlg";
    begin
        Clean(); if not TOpenNew_ErrTDlg(P) then E('open') else begin R_ErrTDlg(P); W_ErrTDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTDlg";
    begin
        Clean(); if not TOpenEdit_ErrTDlg(P) then E('open') else begin R_ErrTDlg(P); W_ErrTDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrTDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTDlg";
    begin
        Clean(); if not TOpenView_ErrTDlg(P) then E('open') else begin R_ErrTDlg(P); W_ErrTDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTDlg');
    end;
    [Test]
    procedure Empty_Run_ErrTDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTDlg"; P: TestPage "PAG OMs ErrTDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTDlg(Pg) then E('run') else begin R_ErrTDlg(P); W_ErrTDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTDlg')]
    procedure Empty_Modal_ErrTDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTDlg";
    begin
        Clean(); if not TryModal_ErrTDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTCapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapDlg";
    begin
        Clean(); if not TOpenNew_ErrTCapDlg(P) then E('open') else begin R_ErrTCapDlg(P); W_ErrTCapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTCapDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTCapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapDlg";
    begin
        Clean(); if not TOpenEdit_ErrTCapDlg(P) then E('open') else begin R_ErrTCapDlg(P); W_ErrTCapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTCapDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrTCapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapDlg";
    begin
        Clean(); if not TOpenView_ErrTCapDlg(P) then E('open') else begin R_ErrTCapDlg(P); W_ErrTCapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTCapDlg');
    end;
    [Test]
    procedure Empty_Run_ErrTCapDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTCapDlg"; P: TestPage "PAG OMs ErrTCapDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTCapDlg(Pg) then E('run') else begin R_ErrTCapDlg(P); W_ErrTCapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTCapDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTCapDlg')]
    procedure Empty_Modal_ErrTCapDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTCapDlg";
    begin
        Clean(); if not TryModal_ErrTCapDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTCapDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrEDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrEDlg";
    begin
        Clean(); if not TOpenNew_ErrEDlg(P) then E('open') else begin R_ErrEDlg(P); W_ErrEDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrEDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrEDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrEDlg";
    begin
        Clean(); if not TOpenEdit_ErrEDlg(P) then E('open') else begin R_ErrEDlg(P); W_ErrEDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrEDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrEDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrEDlg";
    begin
        Clean(); if not TOpenView_ErrEDlg(P) then E('open') else begin R_ErrEDlg(P); W_ErrEDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrEDlg');
    end;
    [Test]
    procedure Empty_Run_ErrEDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrEDlg"; P: TestPage "PAG OMs ErrEDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrEDlg(Pg) then E('run') else begin R_ErrEDlg(P); W_ErrEDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrEDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrEDlg')]
    procedure Empty_Modal_ErrEDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrEDlg";
    begin
        Clean(); if not TryModal_ErrEDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrEDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrECapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapDlg";
    begin
        Clean(); if not TOpenNew_ErrECapDlg(P) then E('open') else begin R_ErrECapDlg(P); W_ErrECapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrECapDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrECapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapDlg";
    begin
        Clean(); if not TOpenEdit_ErrECapDlg(P) then E('open') else begin R_ErrECapDlg(P); W_ErrECapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrECapDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrECapDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapDlg";
    begin
        Clean(); if not TOpenView_ErrECapDlg(P) then E('open') else begin R_ErrECapDlg(P); W_ErrECapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrECapDlg');
    end;
    [Test]
    procedure Empty_Run_ErrECapDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrECapDlg"; P: TestPage "PAG OMs ErrECapDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrECapDlg(Pg) then E('run') else begin R_ErrECapDlg(P); W_ErrECapDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrECapDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrECapDlg')]
    procedure Empty_Modal_ErrECapDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrECapDlg";
    begin
        Clean(); if not TryModal_ErrECapDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrEDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrECapDlg');
    end;
    [Test]
    [HandlerFunctions('HM_TfDlg')]
    procedure Empty_Modal_TfDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TfDlg";
    begin
        Clean(); if not TryModal_TfDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('run=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Empty_Modal_TfDlg');
    end;
    [Test]
    [HandlerFunctions('HM_TfCapDlg')]
    procedure Empty_Modal_TfCapDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TfCapDlg";
    begin
        Clean(); if not TryModal_TfCapDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('run=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Empty_Modal_TfCapDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTInsOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffDlg";
    begin
        Clean(); if not TOpenNew_ErrTInsOffDlg(P) then E('open') else begin R_ErrTInsOffDlg(P); W_ErrTInsOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTInsOffDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTInsOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffDlg";
    begin
        Clean(); if not TOpenEdit_ErrTInsOffDlg(P) then E('open') else begin R_ErrTInsOffDlg(P); W_ErrTInsOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTInsOffDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrTInsOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffDlg";
    begin
        Clean(); if not TOpenView_ErrTInsOffDlg(P) then E('open') else begin R_ErrTInsOffDlg(P); W_ErrTInsOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTInsOffDlg');
    end;
    [Test]
    procedure Empty_Run_ErrTInsOffDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTInsOffDlg"; P: TestPage "PAG OMs ErrTInsOffDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTInsOffDlg(Pg) then E('run') else begin R_ErrTInsOffDlg(P); W_ErrTInsOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTInsOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTInsOffDlg')]
    procedure Empty_Modal_ErrTInsOffDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTInsOffDlg";
    begin
        Clean(); if not TryModal_ErrTInsOffDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTInsOffDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTModOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffDlg";
    begin
        Clean(); if not TOpenNew_ErrTModOffDlg(P) then E('open') else begin R_ErrTModOffDlg(P); W_ErrTModOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTModOffDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTModOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffDlg";
    begin
        Clean(); if not TOpenEdit_ErrTModOffDlg(P) then E('open') else begin R_ErrTModOffDlg(P); W_ErrTModOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTModOffDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrTModOffDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffDlg";
    begin
        Clean(); if not TOpenView_ErrTModOffDlg(P) then E('open') else begin R_ErrTModOffDlg(P); W_ErrTModOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTModOffDlg');
    end;
    [Test]
    procedure Empty_Run_ErrTModOffDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTModOffDlg"; P: TestPage "PAG OMs ErrTModOffDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTModOffDlg(Pg) then E('run') else begin R_ErrTModOffDlg(P); W_ErrTModOffDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTModOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTModOffDlg')]
    procedure Empty_Modal_ErrTModOffDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTModOffDlg";
    begin
        Clean(); if not TryModal_ErrTModOffDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTModOffDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTRoDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoDlg";
    begin
        Clean(); if not TOpenNew_ErrTRoDlg(P) then E('open') else begin R_ErrTRoDlg(P); W_ErrTRoDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenNew_ErrTRoDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTRoDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoDlg";
    begin
        Clean(); if not TOpenEdit_ErrTRoDlg(P) then E('open') else begin R_ErrTRoDlg(P); W_ErrTRoDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenEdit_ErrTRoDlg');
    end;
    [Test]
    procedure Empty_OpenView_ErrTRoDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoDlg";
    begin
        Clean(); if not TOpenView_ErrTRoDlg(P) then E('open') else begin R_ErrTRoDlg(P); W_ErrTRoDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenView_ErrTRoDlg');
    end;
    [Test]
    procedure Empty_Run_ErrTRoDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTRoDlg"; P: TestPage "PAG OMs ErrTRoDlg";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTRoDlg(Pg) then E('run') else begin R_ErrTRoDlg(P); W_ErrTRoDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_Run_ErrTRoDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTRoDlg')]
    procedure Empty_Modal_ErrTRoDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTRoDlg";
    begin
        Clean(); if not TryModal_ErrTRoDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=0;', Saw, 'Empty_Modal_ErrTRoDlg');
    end;
    [Test]
    procedure Empty_OpenNew_SubDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubDlg";
    begin
        Clean(); if not TOpenNew_SubDlg(P) then E('open') else begin R_SubDlg(P); W_SubDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_SubDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_SubDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubDlg";
    begin
        Clean(); if not TOpenEdit_SubDlg(P) then E('open') else begin R_SubDlg(P); W_SubDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_SubDlg');
    end;
    [Test]
    procedure Empty_OpenView_SubDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubDlg";
    begin
        Clean(); if not TOpenView_SubDlg(P) then E('open') else begin R_SubDlg(P); W_SubDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_SubDlg');
    end;
    [Test]
    procedure Empty_Run_SubDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs SubDlg"; P: TestPage "PAG OMs SubDlg";
    begin
        Clean(); P.Trap(); if not TryRun_SubDlg(Pg) then E('run') else begin R_SubDlg(P); W_SubDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_SubDlg');
    end;
    [Test]
    [HandlerFunctions('HM_SubDlg')]
    procedure Empty_Modal_SubDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs SubDlg";
    begin
        Clean(); if not TryModal_SubDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_SubDlg');
    end;
    [Test]
    procedure Empty_OpenNew_XErrDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrDlg";
    begin
        Clean(); if not TOpenNew_XErrDlg(P) then E('open') else begin R_XErrDlg(P); W_XErrDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_XErrDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_XErrDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrDlg";
    begin
        Clean(); if not TOpenEdit_XErrDlg(P) then E('open') else begin R_XErrDlg(P); W_XErrDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_XErrDlg');
    end;
    [Test]
    procedure Empty_OpenView_XErrDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrDlg";
    begin
        Clean(); if not TOpenView_XErrDlg(P) then E('open') else begin R_XErrDlg(P); W_XErrDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_XErrDlg');
    end;
    [Test]
    procedure Empty_Run_XErrDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XErrDlg"; P: TestPage "PAG OMs XErrDlg";
    begin
        Clean(); P.Trap(); if not TryRun_XErrDlg(Pg) then E('run') else begin R_XErrDlg(P); W_XErrDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_XErrDlg');
    end;
    [Test]
    [HandlerFunctions('HM_XErrDlg')]
    procedure Empty_Modal_XErrDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XErrDlg";
    begin
        Clean(); if not TryModal_XErrDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrDlg;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_XErrDlg');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTNav";
    begin
        Clean(); if not TOpenNew_ErrTNav(P) then E('open') else begin R_ErrTNav(P); W_ErrTNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTNav";
    begin
        Clean(); if not TOpenEdit_ErrTNav(P) then E('open') else begin R_ErrTNav(P); W_ErrTNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrTNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTNav";
    begin
        Clean(); if not TOpenView_ErrTNav(P) then E('open') else begin R_ErrTNav(P); W_ErrTNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTNav');
    end;
    [Test]
    procedure Empty_Run_ErrTNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTNav"; P: TestPage "PAG OMs ErrTNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTNav(Pg) then E('run') else begin R_ErrTNav(P); W_ErrTNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTNav')]
    procedure Empty_Modal_ErrTNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTNav";
    begin
        Clean(); if not TryModal_ErrTNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTNav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTCapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapNav";
    begin
        Clean(); if not TOpenNew_ErrTCapNav(P) then E('open') else begin R_ErrTCapNav(P); W_ErrTCapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTCapNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTCapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapNav";
    begin
        Clean(); if not TOpenEdit_ErrTCapNav(P) then E('open') else begin R_ErrTCapNav(P); W_ErrTCapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTCapNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrTCapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTCapNav";
    begin
        Clean(); if not TOpenView_ErrTCapNav(P) then E('open') else begin R_ErrTCapNav(P); W_ErrTCapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTCapNav');
    end;
    [Test]
    procedure Empty_Run_ErrTCapNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTCapNav"; P: TestPage "PAG OMs ErrTCapNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTCapNav(Pg) then E('run') else begin R_ErrTCapNav(P); W_ErrTCapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTCapNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTCapNav')]
    procedure Empty_Modal_ErrTCapNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTCapNav";
    begin
        Clean(); if not TryModal_ErrTCapNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap ErrTNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTCapNav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrENav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrENav";
    begin
        Clean(); if not TOpenNew_ErrENav(P) then E('open') else begin R_ErrENav(P); W_ErrENav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrENav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrENav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrENav";
    begin
        Clean(); if not TOpenEdit_ErrENav(P) then E('open') else begin R_ErrENav(P); W_ErrENav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrENav');
    end;
    [Test]
    procedure Empty_OpenView_ErrENav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrENav";
    begin
        Clean(); if not TOpenView_ErrENav(P) then E('open') else begin R_ErrENav(P); W_ErrENav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrENav');
    end;
    [Test]
    procedure Empty_Run_ErrENav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrENav"; P: TestPage "PAG OMs ErrENav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrENav(Pg) then E('run') else begin R_ErrENav(P); W_ErrENav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrENav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrENav')]
    procedure Empty_Modal_ErrENav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrENav";
    begin
        Clean(); if not TryModal_ErrENav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrENav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrECapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapNav";
    begin
        Clean(); if not TOpenNew_ErrECapNav(P) then E('open') else begin R_ErrECapNav(P); W_ErrECapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrECapNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrECapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapNav";
    begin
        Clean(); if not TOpenEdit_ErrECapNav(P) then E('open') else begin R_ErrECapNav(P); W_ErrECapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrECapNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrECapNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrECapNav";
    begin
        Clean(); if not TOpenView_ErrECapNav(P) then E('open') else begin R_ErrECapNav(P); W_ErrECapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrECapNav');
    end;
    [Test]
    procedure Empty_Run_ErrECapNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrECapNav"; P: TestPage "PAG OMs ErrECapNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrECapNav(Pg) then E('run') else begin R_ErrECapNav(P); W_ErrECapNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrECapNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrECapNav')]
    procedure Empty_Modal_ErrECapNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrECapNav";
    begin
        Clean(); if not TryModal_ErrECapNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap ErrENav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrECapNav');
    end;
    [Test]
    [HandlerFunctions('HM_TfNav')]
    procedure Empty_Modal_TfNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TfNav";
    begin
        Clean(); if not TryModal_TfNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('run=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Empty_Modal_TfNav');
    end;
    [Test]
    [HandlerFunctions('HM_TfCapNav')]
    procedure Empty_Modal_TfCapNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TfCapNav";
    begin
        Clean(); if not TryModal_TfCapNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('run=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Empty_Modal_TfCapNav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTInsOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffNav";
    begin
        Clean(); if not TOpenNew_ErrTInsOffNav(P) then E('open') else begin R_ErrTInsOffNav(P); W_ErrTInsOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTInsOffNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTInsOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffNav";
    begin
        Clean(); if not TOpenEdit_ErrTInsOffNav(P) then E('open') else begin R_ErrTInsOffNav(P); W_ErrTInsOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTInsOffNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrTInsOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTInsOffNav";
    begin
        Clean(); if not TOpenView_ErrTInsOffNav(P) then E('open') else begin R_ErrTInsOffNav(P); W_ErrTInsOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTInsOffNav');
    end;
    [Test]
    procedure Empty_Run_ErrTInsOffNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTInsOffNav"; P: TestPage "PAG OMs ErrTInsOffNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTInsOffNav(Pg) then E('run') else begin R_ErrTInsOffNav(P); W_ErrTInsOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTInsOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTInsOffNav')]
    procedure Empty_Modal_ErrTInsOffNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTInsOffNav";
    begin
        Clean(); if not TryModal_ErrTInsOffNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTInsOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTInsOffNav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTModOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffNav";
    begin
        Clean(); if not TOpenNew_ErrTModOffNav(P) then E('open') else begin R_ErrTModOffNav(P); W_ErrTModOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_ErrTModOffNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTModOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffNav";
    begin
        Clean(); if not TOpenEdit_ErrTModOffNav(P) then E('open') else begin R_ErrTModOffNav(P); W_ErrTModOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_ErrTModOffNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrTModOffNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTModOffNav";
    begin
        Clean(); if not TOpenView_ErrTModOffNav(P) then E('open') else begin R_ErrTModOffNav(P); W_ErrTModOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_ErrTModOffNav');
    end;
    [Test]
    procedure Empty_Run_ErrTModOffNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTModOffNav"; P: TestPage "PAG OMs ErrTModOffNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTModOffNav(Pg) then E('run') else begin R_ErrTModOffNav(P); W_ErrTModOffNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_ErrTModOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTModOffNav')]
    procedure Empty_Modal_ErrTModOffNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTModOffNav";
    begin
        Clean(); if not TryModal_ErrTModOffNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=PAG OMs ErrTModOffNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_ErrTModOffNav');
    end;
    [Test]
    procedure Empty_OpenNew_ErrTRoNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoNav";
    begin
        Clean(); if not TOpenNew_ErrTRoNav(P) then E('open') else begin R_ErrTRoNav(P); W_ErrTRoNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenNew_ErrTRoNav');
    end;
    [Test]
    procedure Empty_OpenEdit_ErrTRoNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoNav";
    begin
        Clean(); if not TOpenEdit_ErrTRoNav(P) then E('open') else begin R_ErrTRoNav(P); W_ErrTRoNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenEdit_ErrTRoNav');
    end;
    [Test]
    procedure Empty_OpenView_ErrTRoNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs ErrTRoNav";
    begin
        Clean(); if not TOpenView_ErrTRoNav(P) then E('open') else begin R_ErrTRoNav(P); W_ErrTRoNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_OpenView_ErrTRoNav');
    end;
    [Test]
    procedure Empty_Run_ErrTRoNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTRoNav"; P: TestPage "PAG OMs ErrTRoNav";
    begin
        Clean(); P.Trap(); if not TryRun_ErrTRoNav(Pg) then E('run') else begin R_ErrTRoNav(P); W_ErrTRoNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=0;', Saw, 'Empty_Run_ErrTRoNav');
    end;
    [Test]
    [HandlerFunctions('HM_ErrTRoNav')]
    procedure Empty_Modal_ErrTRoNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs ErrTRoNav";
    begin
        Clean(); if not TryModal_ErrTRoNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=No;cap=PAG OMs ErrTRoNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=0;', Saw, 'Empty_Modal_ErrTRoNav');
    end;
    [Test]
    procedure Empty_OpenNew_SubNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubNav";
    begin
        Clean(); if not TOpenNew_SubNav(P) then E('open') else begin R_SubNav(P); W_SubNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_SubNav');
    end;
    [Test]
    procedure Empty_OpenEdit_SubNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubNav";
    begin
        Clean(); if not TOpenEdit_SubNav(P) then E('open') else begin R_SubNav(P); W_SubNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_SubNav');
    end;
    [Test]
    procedure Empty_OpenView_SubNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs SubNav";
    begin
        Clean(); if not TOpenView_SubNav(P) then E('open') else begin R_SubNav(P); W_SubNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_SubNav');
    end;
    [Test]
    procedure Empty_Run_SubNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs SubNav"; P: TestPage "PAG OMs SubNav";
    begin
        Clean(); P.Trap(); if not TryRun_SubNav(Pg) then E('run') else begin R_SubNav(P); W_SubNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_SubNav');
    end;
    [Test]
    [HandlerFunctions('HM_SubNav')]
    procedure Empty_Modal_SubNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs SubNav";
    begin
        Clean(); if not TryModal_SubNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=sub boom;n0=1;pe=Yes;cap=PAG OMs SubNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_SubNav');
    end;
    [Test]
    procedure Empty_OpenNew_XErrNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrNav";
    begin
        Clean(); if not TOpenNew_XErrNav(P) then E('open') else begin R_XErrNav(P); W_XErrNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_XErrNav');
    end;
    [Test]
    procedure Empty_OpenEdit_XErrNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrNav";
    begin
        Clean(); if not TOpenEdit_XErrNav(P) then E('open') else begin R_XErrNav(P); W_XErrNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_XErrNav');
    end;
    [Test]
    procedure Empty_OpenView_XErrNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XErrNav";
    begin
        Clean(); if not TOpenView_XErrNav(P) then E('open') else begin R_XErrNav(P); W_XErrNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_XErrNav');
    end;
    [Test]
    procedure Empty_Run_XErrNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XErrNav"; P: TestPage "PAG OMs XErrNav";
    begin
        Clean(); P.Trap(); if not TryRun_XErrNav(Pg) then E('run') else begin R_XErrNav(P); W_XErrNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_XErrNav');
    end;
    [Test]
    [HandlerFunctions('HM_XErrNav')]
    procedure Empty_Modal_XErrNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XErrNav";
    begin
        Clean(); if not TryModal_XErrNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=ext boom;n0=1;pe=Yes;cap=PAG OMs XErrNav;no=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_XErrNav');
    end;
    [Test]
    procedure Empty_OpenNew_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        Init(); if not TOpenNew_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenNew_StvDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        Init(); if not TOpenEdit_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenEdit_StvDlg');
    end;
    [Test]
    procedure Empty_OpenView_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        Init(); if not TOpenView_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenView_StvDlg');
    end;
    [Test]
    procedure Empty_Run_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvDlg"; P: TestPage "PAG OMs StvDlg";
    begin
        Init(); P.Trap(); if not TryRun_StvDlg(Pg) then E('run') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_Run_StvDlg');
    end;
    [Test]
    [HandlerFunctions('HM_StvDlg')]
    procedure Empty_Modal_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvDlg";
    begin
        Init(); if not TryModal_StvDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_StvDlg');
    end;
    [Test]
    procedure Rows_OpenNew_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        InitZ(); if not TOpenNew_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenNew_StvDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        InitZ(); if not TOpenEdit_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenEdit_StvDlg');
    end;
    [Test]
    procedure Rows_OpenView_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvDlg";
    begin
        InitZ(); if not TOpenView_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenView_StvDlg');
    end;
    [Test]
    procedure Rows_Run_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvDlg"; P: TestPage "PAG OMs StvDlg";
    begin
        InitZ(); P.Trap(); if not TryRun_StvDlg(Pg) then E('run') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_Run_StvDlg');
    end;
    [Test]
    [HandlerFunctions('HM_StvDlg')]
    procedure Rows_Modal_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvDlg";
    begin
        InitZ(); if not TryModal_StvDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvDlg - R3;no=R3;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_StvDlg');
    end;
    [Test]
    procedure Empty_OpenNew_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        Init(); if not TOpenNew_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenNew_FltDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        Init(); if not TOpenEdit_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenEdit_FltDlg');
    end;
    [Test]
    procedure Empty_OpenView_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        Init(); if not TOpenView_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenView_FltDlg');
    end;
    [Test]
    procedure Empty_Run_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltDlg"; P: TestPage "PAG OMs FltDlg";
    begin
        Init(); P.Trap(); if not TryRun_FltDlg(Pg) then E('run') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_Run_FltDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FltDlg')]
    procedure Empty_Modal_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltDlg";
    begin
        Init(); if not TryModal_FltDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_FltDlg');
    end;
    [Test]
    procedure Rows_OpenNew_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        InitZ(); if not TOpenNew_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenNew_FltDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        InitZ(); if not TOpenEdit_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenEdit_FltDlg');
    end;
    [Test]
    procedure Rows_OpenView_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltDlg";
    begin
        InitZ(); if not TOpenView_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenView_FltDlg');
    end;
    [Test]
    procedure Rows_Run_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltDlg"; P: TestPage "PAG OMs FltDlg";
    begin
        InitZ(); P.Trap(); if not TryRun_FltDlg(Pg) then E('run') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltDlg - R3;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_Run_FltDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FltDlg')]
    procedure Rows_Modal_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltDlg";
    begin
        InitZ(); if not TryModal_FltDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltDlg - R3;no=R3;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_FltDlg');
    end;
    [Test]
    procedure Empty_OpenNew_TmpDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpDlg";
    begin
        Clean(); if not TOpenNew_TmpDlg(P) then E('open') else begin R_TmpDlg(P); W_TmpDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_TmpDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_TmpDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpDlg";
    begin
        Clean(); if not TOpenEdit_TmpDlg(P) then E('open') else begin R_TmpDlg(P); W_TmpDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_TmpDlg');
    end;
    [Test]
    procedure Empty_OpenView_TmpDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpDlg";
    begin
        Clean(); if not TOpenView_TmpDlg(P) then E('open') else begin R_TmpDlg(P); W_TmpDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_TmpDlg');
    end;
    [Test]
    procedure Empty_Run_TmpDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TmpDlg"; P: TestPage "PAG OMs TmpDlg";
    begin
        Clean(); P.Trap(); if not TryRun_TmpDlg(Pg) then E('run') else begin R_TmpDlg(P); W_TmpDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_TmpDlg');
    end;
    [Test]
    [HandlerFunctions('HM_TmpDlg')]
    procedure Empty_Modal_TmpDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TmpDlg";
    begin
        Clean(); if not TryModal_TmpDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_TmpDlg');
    end;
    [Test]
    procedure Empty_OpenNew_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Clean(); if not TOpenNew_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_PartDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Clean(); if not TOpenEdit_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_PartDlg');
    end;
    [Test]
    procedure Empty_OpenView_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Clean(); if not TOpenView_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_PartDlg');
    end;
    [Test]
    procedure Empty_Run_PartDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartDlg"; P: TestPage "PAG OMs PartDlg";
    begin
        Clean(); P.Trap(); if not TryRun_PartDlg(Pg) then E('run') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_PartDlg');
    end;
    [Test]
    [HandlerFunctions('HM_PartDlg')]
    procedure Empty_Modal_PartDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartDlg";
    begin
        Clean(); if not TryModal_PartDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_PartDlg');
    end;
    [Test]
    procedure Rows_OpenNew_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Init(); if not TOpenNew_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_PartDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Init(); if not TOpenEdit_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_PartDlg');
    end;
    [Test]
    procedure Rows_OpenView_PartDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartDlg";
    begin
        Init(); if not TOpenView_PartDlg(P) then E('open') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_PartDlg');
    end;
    [Test]
    procedure Rows_Run_PartDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartDlg"; P: TestPage "PAG OMs PartDlg";
    begin
        Init(); P.Trap(); if not TryRun_PartDlg(Pg) then E('run') else begin R_PartDlg(P); W_PartDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_PartDlg');
    end;
    [Test]
    [HandlerFunctions('HM_PartDlg')]
    procedure Rows_Modal_PartDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartDlg";
    begin
        Init(); if not TryModal_PartDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartDlg - R1;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_PartDlg');
    end;
    [Test]
    procedure Empty_OpenNew_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Clean(); if not TOpenNew_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_DelDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Clean(); if not TOpenEdit_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_DelDlg');
    end;
    [Test]
    procedure Empty_OpenView_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Clean(); if not TOpenView_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_DelDlg');
    end;
    [Test]
    procedure Empty_Run_DelDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelDlg"; P: TestPage "PAG OMs DelDlg";
    begin
        Clean(); P.Trap(); if not TryRun_DelDlg(Pg) then E('run') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_DelDlg');
    end;
    [Test]
    [HandlerFunctions('HM_DelDlg')]
    procedure Empty_Modal_DelDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelDlg";
    begin
        Clean(); if not TryModal_DelDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_DelDlg');
    end;
    [Test]
    procedure Rows_OpenNew_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Init(); if not TOpenNew_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_DelDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Init(); if not TOpenEdit_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_DelDlg');
    end;
    [Test]
    procedure Rows_OpenView_DelDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelDlg";
    begin
        Init(); if not TOpenView_DelDlg(P) then E('open') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_DelDlg');
    end;
    [Test]
    procedure Rows_Run_DelDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelDlg"; P: TestPage "PAG OMs DelDlg";
    begin
        Init(); P.Trap(); if not TryRun_DelDlg(Pg) then E('run') else begin R_DelDlg(P); W_DelDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_DelDlg');
    end;
    [Test]
    [HandlerFunctions('HM_DelDlg')]
    procedure Rows_Modal_DelDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelDlg";
    begin
        Init(); if not TryModal_DelDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelDlg - R1;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_DelDlg');
    end;
    [Test]
    procedure Empty_OpenNew_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Clean(); if not TOpenNew_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepDlg;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenNew_RepDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Clean(); if not TOpenEdit_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepDlg;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenEdit_RepDlg');
    end;
    [Test]
    procedure Empty_OpenView_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Clean(); if not TOpenView_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepDlg;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenView_RepDlg');
    end;
    [Test]
    procedure Empty_Run_RepDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepDlg"; P: TestPage "PAG OMs RepDlg";
    begin
        Clean(); P.Trap(); if not TryRun_RepDlg(Pg) then E('run') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepDlg;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_Run_RepDlg');
    end;
    [Test]
    [HandlerFunctions('HM_RepDlg')]
    procedure Empty_Modal_RepDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepDlg";
    begin
        Clean(); if not TryModal_RepDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepDlg;no=;note=NEW;nameE=Yes;set=ok;n=2;', Saw, 'Empty_Modal_RepDlg');
    end;
    [Test]
    procedure Rows_OpenNew_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Init(); if not TOpenNew_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_RepDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Init(); if not TOpenEdit_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_RepDlg');
    end;
    [Test]
    procedure Rows_OpenView_RepDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepDlg";
    begin
        Init(); if not TOpenView_RepDlg(P) then E('open') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_RepDlg');
    end;
    [Test]
    procedure Rows_Run_RepDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepDlg"; P: TestPage "PAG OMs RepDlg";
    begin
        Init(); P.Trap(); if not TryRun_RepDlg(Pg) then E('run') else begin R_RepDlg(P); W_RepDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_RepDlg');
    end;
    [Test]
    [HandlerFunctions('HM_RepDlg')]
    procedure Rows_Modal_RepDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepDlg";
    begin
        Init(); if not TryModal_RepDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepDlg - R1;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_RepDlg');
    end;
    [Test]
    procedure Empty_OpenNew_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        Init(); if not TOpenNew_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenNew_StvNav');
    end;
    [Test]
    procedure Empty_OpenEdit_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        Init(); if not TOpenEdit_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenEdit_StvNav');
    end;
    [Test]
    procedure Empty_OpenView_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        Init(); if not TOpenView_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenView_StvNav');
    end;
    [Test]
    procedure Empty_Run_StvNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvNav"; P: TestPage "PAG OMs StvNav";
    begin
        Init(); P.Trap(); if not TryRun_StvNav(Pg) then E('run') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_Run_StvNav');
    end;
    [Test]
    [HandlerFunctions('HM_StvNav')]
    procedure Empty_Modal_StvNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvNav";
    begin
        Init(); if not TryModal_StvNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs StvNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_StvNav');
    end;
    [Test]
    procedure Rows_OpenNew_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        InitZ(); if not TOpenNew_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenNew_StvNav');
    end;
    [Test]
    procedure Rows_OpenEdit_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        InitZ(); if not TOpenEdit_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenEdit_StvNav');
    end;
    [Test]
    procedure Rows_OpenView_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs StvNav";
    begin
        InitZ(); if not TOpenView_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenView_StvNav');
    end;
    [Test]
    procedure Rows_Run_StvNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvNav"; P: TestPage "PAG OMs StvNav";
    begin
        InitZ(); P.Trap(); if not TryRun_StvNav(Pg) then E('run') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_Run_StvNav');
    end;
    [Test]
    [HandlerFunctions('HM_StvNav')]
    procedure Rows_Modal_StvNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs StvNav";
    begin
        InitZ(); if not TryModal_StvNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs StvNav;no=R3;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_StvNav');
    end;
    [Test]
    procedure Empty_OpenNew_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        Init(); if not TOpenNew_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenNew_FltNav');
    end;
    [Test]
    procedure Empty_OpenEdit_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        Init(); if not TOpenEdit_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenEdit_FltNav');
    end;
    [Test]
    procedure Empty_OpenView_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        Init(); if not TOpenView_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_OpenView_FltNav');
    end;
    [Test]
    procedure Empty_Run_FltNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltNav"; P: TestPage "PAG OMs FltNav";
    begin
        Init(); P.Trap(); if not TryRun_FltNav(Pg) then E('run') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;r1=First;n=1;', Saw, 'Empty_Run_FltNav');
    end;
    [Test]
    [HandlerFunctions('HM_FltNav')]
    procedure Empty_Modal_FltNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltNav";
    begin
        Init(); if not TryModal_FltNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs FltNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_FltNav');
    end;
    [Test]
    procedure Rows_OpenNew_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        InitZ(); if not TOpenNew_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenNew_FltNav');
    end;
    [Test]
    procedure Rows_OpenEdit_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        InitZ(); if not TOpenEdit_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenEdit_FltNav');
    end;
    [Test]
    procedure Rows_OpenView_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs FltNav";
    begin
        InitZ(); if not TOpenView_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_OpenView_FltNav');
    end;
    [Test]
    procedure Rows_Run_FltNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltNav"; P: TestPage "PAG OMs FltNav";
    begin
        InitZ(); P.Trap(); if not TryRun_FltNav(Pg) then E('run') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltNav;no=R3;note=;nameE=Yes;set=ok;rows=3;r1=First;r3=Typed;n=0;', Saw, 'Rows_Run_FltNav');
    end;
    [Test]
    [HandlerFunctions('HM_FltNav')]
    procedure Rows_Modal_FltNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs FltNav";
    begin
        InitZ(); if not TryModal_FltNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs FltNav;no=R3;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_FltNav');
    end;
    [Test]
    procedure Empty_OpenNew_TmpNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpNav";
    begin
        Clean(); if not TOpenNew_TmpNav(P) then E('open') else begin R_TmpNav(P); W_TmpNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_TmpNav');
    end;
    [Test]
    procedure Empty_OpenEdit_TmpNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpNav";
    begin
        Clean(); if not TOpenEdit_TmpNav(P) then E('open') else begin R_TmpNav(P); W_TmpNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_TmpNav');
    end;
    [Test]
    procedure Empty_OpenView_TmpNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs TmpNav";
    begin
        Clean(); if not TOpenView_TmpNav(P) then E('open') else begin R_TmpNav(P); W_TmpNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_TmpNav');
    end;
    [Test]
    procedure Empty_Run_TmpNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TmpNav"; P: TestPage "PAG OMs TmpNav";
    begin
        Clean(); P.Trap(); if not TryRun_TmpNav(Pg) then E('run') else begin R_TmpNav(P); W_TmpNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_TmpNav');
    end;
    [Test]
    [HandlerFunctions('HM_TmpNav')]
    procedure Empty_Modal_TmpNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs TmpNav";
    begin
        Clean(); if not TryModal_TmpNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs TmpNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_TmpNav');
    end;
    [Test]
    procedure Empty_OpenNew_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Clean(); if not TOpenNew_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_PartNav');
    end;
    [Test]
    procedure Empty_OpenEdit_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Clean(); if not TOpenEdit_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_PartNav');
    end;
    [Test]
    procedure Empty_OpenView_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Clean(); if not TOpenView_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_PartNav');
    end;
    [Test]
    procedure Empty_Run_PartNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartNav"; P: TestPage "PAG OMs PartNav";
    begin
        Clean(); P.Trap(); if not TryRun_PartNav(Pg) then E('run') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_PartNav');
    end;
    [Test]
    [HandlerFunctions('HM_PartNav')]
    procedure Empty_Modal_PartNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartNav";
    begin
        Clean(); if not TryModal_PartNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs PartNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_PartNav');
    end;
    [Test]
    procedure Rows_OpenNew_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Init(); if not TOpenNew_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_PartNav');
    end;
    [Test]
    procedure Rows_OpenEdit_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Init(); if not TOpenEdit_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_PartNav');
    end;
    [Test]
    procedure Rows_OpenView_PartNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs PartNav";
    begin
        Init(); if not TOpenView_PartNav(P) then E('open') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_PartNav');
    end;
    [Test]
    procedure Rows_Run_PartNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartNav"; P: TestPage "PAG OMs PartNav";
    begin
        Init(); P.Trap(); if not TryRun_PartNav(Pg) then E('run') else begin R_PartNav(P); W_PartNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_PartNav');
    end;
    [Test]
    [HandlerFunctions('HM_PartNav')]
    procedure Rows_Modal_PartNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs PartNav";
    begin
        Init(); if not TryModal_PartNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs PartNav;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_PartNav');
    end;
    [Test]
    procedure Empty_OpenNew_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Clean(); if not TOpenNew_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_DelNav');
    end;
    [Test]
    procedure Empty_OpenEdit_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Clean(); if not TOpenEdit_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_DelNav');
    end;
    [Test]
    procedure Empty_OpenView_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Clean(); if not TOpenView_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_DelNav');
    end;
    [Test]
    procedure Empty_Run_DelNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelNav"; P: TestPage "PAG OMs DelNav";
    begin
        Clean(); P.Trap(); if not TryRun_DelNav(Pg) then E('run') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_DelNav');
    end;
    [Test]
    [HandlerFunctions('HM_DelNav')]
    procedure Empty_Modal_DelNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelNav";
    begin
        Clean(); if not TryModal_DelNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs DelNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_DelNav');
    end;
    [Test]
    procedure Rows_OpenNew_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Init(); if not TOpenNew_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_DelNav');
    end;
    [Test]
    procedure Rows_OpenEdit_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Init(); if not TOpenEdit_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_DelNav');
    end;
    [Test]
    procedure Rows_OpenView_DelNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs DelNav";
    begin
        Init(); if not TOpenView_DelNav(P) then E('open') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_DelNav');
    end;
    [Test]
    procedure Rows_Run_DelNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelNav"; P: TestPage "PAG OMs DelNav";
    begin
        Init(); P.Trap(); if not TryRun_DelNav(Pg) then E('run') else begin R_DelNav(P); W_DelNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_DelNav');
    end;
    [Test]
    [HandlerFunctions('HM_DelNav')]
    procedure Rows_Modal_DelNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs DelNav";
    begin
        Init(); if not TryModal_DelNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs DelNav;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_DelNav');
    end;
    [Test]
    procedure Empty_OpenNew_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Clean(); if not TOpenNew_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepNav;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenNew_RepNav');
    end;
    [Test]
    procedure Empty_OpenEdit_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Clean(); if not TOpenEdit_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepNav;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenEdit_RepNav');
    end;
    [Test]
    procedure Empty_OpenView_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Clean(); if not TOpenView_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepNav;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_OpenView_RepNav');
    end;
    [Test]
    procedure Empty_Run_RepNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepNav"; P: TestPage "PAG OMs RepNav";
    begin
        Clean(); P.Trap(); if not TryRun_RepNav(Pg) then E('run') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepNav;no=;note=NEW;nameE=Yes;set=ok;rows=1;blank=Typed;n=2;', Saw, 'Empty_Run_RepNav');
    end;
    [Test]
    [HandlerFunctions('HM_RepNav')]
    procedure Empty_Modal_RepNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepNav";
    begin
        Clean(); if not TryModal_RepNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=2;pe=Yes;cap=PAG OMs RepNav;no=;note=NEW;nameE=Yes;set=ok;n=2;', Saw, 'Empty_Modal_RepNav');
    end;
    [Test]
    procedure Rows_OpenNew_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Init(); if not TOpenNew_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_RepNav');
    end;
    [Test]
    procedure Rows_OpenEdit_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Init(); if not TOpenEdit_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_RepNav');
    end;
    [Test]
    procedure Rows_OpenView_RepNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs RepNav";
    begin
        Init(); if not TOpenView_RepNav(P) then E('open') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_RepNav');
    end;
    [Test]
    procedure Rows_Run_RepNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepNav"; P: TestPage "PAG OMs RepNav";
    begin
        Init(); P.Trap(); if not TryRun_RepNav(Pg) then E('run') else begin R_RepNav(P); W_RepNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_RepNav');
    end;
    [Test]
    [HandlerFunctions('HM_RepNav')]
    procedure Rows_Modal_RepNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs RepNav";
    begin
        Init(); if not TryModal_RepNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs RepNav;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_RepNav');
    end;
    [Test]
    procedure Empty_OpenNew_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Clean(); if not TOpenNew_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_XFDlg');
    end;
    [Test]
    procedure Empty_OpenEdit_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Clean(); if not TOpenEdit_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_XFDlg');
    end;
    [Test]
    procedure Empty_OpenView_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Clean(); if not TOpenView_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_XFDlg');
    end;
    [Test]
    procedure Empty_Run_XFDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFDlg"; P: TestPage "PAG OMs XFDlg";
    begin
        Clean(); P.Trap(); if not TryRun_XFDlg(Pg) then E('run') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_XFDlg');
    end;
    [Test]
    [HandlerFunctions('HM_XFDlg')]
    procedure Empty_Modal_XFDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFDlg";
    begin
        Clean(); if not TryModal_XFDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_XFDlg');
    end;
    [Test]
    procedure Rows_OpenNew_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Init(); if not TOpenNew_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_XFDlg');
    end;
    [Test]
    procedure Rows_OpenEdit_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Init(); if not TOpenEdit_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_XFDlg');
    end;
    [Test]
    procedure Rows_OpenView_XFDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFDlg";
    begin
        Init(); if not TOpenView_XFDlg(P) then E('open') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_XFDlg');
    end;
    [Test]
    procedure Rows_Run_XFDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFDlg"; P: TestPage "PAG OMs XFDlg";
    begin
        Init(); P.Trap(); if not TryRun_XFDlg(Pg) then E('run') else begin R_XFDlg(P); W_XFDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFDlg - R1;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_XFDlg');
    end;
    [Test]
    [HandlerFunctions('HM_XFDlg')]
    procedure Rows_Modal_XFDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFDlg";
    begin
        Init(); if not TryModal_XFDlg(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFDlg - R1;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_XFDlg');
    end;
    [Test]
    procedure Empty_OpenNew_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Clean(); if not TOpenNew_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenNew_XFNav');
    end;
    [Test]
    procedure Empty_OpenEdit_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Clean(); if not TOpenEdit_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenEdit_XFNav');
    end;
    [Test]
    procedure Empty_OpenView_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Clean(); if not TOpenView_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_OpenView_XFNav');
    end;
    [Test]
    procedure Empty_Run_XFNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFNav"; P: TestPage "PAG OMs XFNav";
    begin
        Clean(); P.Trap(); if not TryRun_XFNav(Pg) then E('run') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Empty_Run_XFNav');
    end;
    [Test]
    [HandlerFunctions('HM_XFNav')]
    procedure Empty_Modal_XFNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFNav";
    begin
        Clean(); if not TryModal_XFNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Modal_XFNav');
    end;
    [Test]
    procedure Rows_OpenNew_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Init(); if not TOpenNew_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenNew_XFNav');
    end;
    [Test]
    procedure Rows_OpenEdit_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Init(); if not TOpenEdit_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenEdit_XFNav');
    end;
    [Test]
    procedure Rows_OpenView_XFNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMs XFNav";
    begin
        Init(); if not TOpenView_XFNav(P) then E('open') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OpenView_XFNav');
    end;
    [Test]
    procedure Rows_Run_XFNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFNav"; P: TestPage "PAG OMs XFNav";
    begin
        Init(); P.Trap(); if not TryRun_XFNav(Pg) then E('run') else begin R_XFNav(P); W_XFNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFNav;no=R1;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_Run_XFNav');
    end;
    [Test]
    [HandlerFunctions('HM_XFNav')]
    procedure Rows_Modal_XFNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMs XFNav";
    begin
        Init(); if not TryModal_XFNav(Pg) then E('run');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs XFNav;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Modal_XFNav');
    end;
    [Test]
    [HandlerFunctions('HM_Dlg')]
    procedure Empty_Create_Dlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_Dlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs Dlg;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Empty_Create_Dlg');
    end;
    [Test]
    [HandlerFunctions('HM_Dlg')]
    procedure Rows_Create_Dlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_Dlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs Dlg;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Rows_Create_Dlg');
    end;
    [Test]
    [HandlerFunctions('HM_InsOffDlg')]
    procedure Empty_Create_InsOffDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_InsOffDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs InsOffDlg;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Create_InsOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_InsOffDlg')]
    procedure Rows_Create_InsOffDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_InsOffDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs InsOffDlg - R1;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Create_InsOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ModOffDlg')]
    procedure Empty_Create_ModOffDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_ModOffDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ModOffDlg;no=;note=NEW;nameE=No;set=ok;act=ERR[Page cannot be saved.];n=1;', Saw, 'Empty_Create_ModOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_ModOffDlg')]
    procedure Rows_Create_ModOffDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_ModOffDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ModOffDlg;no=;note=NEW;nameE=No;set=ok;act=ERR[Page cannot be saved.];n=1;', Saw, 'Rows_Create_ModOffDlg');
    end;
    [Test]
    [HandlerFunctions('HM_RoDlg')]
    procedure Empty_Create_RoDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_RoDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=No;cap=PAG OMs RoDlg;no=;note=NEW;nameE=No;set=ok;n=1;', Saw, 'Empty_Create_RoDlg');
    end;
    [Test]
    [HandlerFunctions('HM_RoDlg')]
    procedure Rows_Create_RoDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_RoDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=No;cap=PAG OMs RoDlg;no=;note=NEW;nameE=No;set=ok;n=1;', Saw, 'Rows_Create_RoDlg');
    end;
    [Test]
    [HandlerFunctions('HM_XFDlg')]
    procedure Empty_Create_XFDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_XFDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Empty_Create_XFDlg');
    end;
    [Test]
    [HandlerFunctions('HM_XFDlg')]
    procedure Rows_Create_XFDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_XFDlg(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFDlg;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Rows_Create_XFDlg');
    end;
    [Test]
    [HandlerFunctions('HM_Nav')]
    procedure Empty_Create_Nav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_Nav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs Nav;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Empty_Create_Nav');
    end;
    [Test]
    [HandlerFunctions('HM_Nav')]
    procedure Rows_Create_Nav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_Nav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs Nav;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Rows_Create_Nav');
    end;
    [Test]
    [HandlerFunctions('HM_InsOffNav')]
    procedure Empty_Create_InsOffNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_InsOffNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs InsOffNav;no=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];n=1;', Saw, 'Empty_Create_InsOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_InsOffNav')]
    procedure Rows_Create_InsOffNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_InsOffNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMs InsOffNav;no=R1;note=;nameE=Yes;set=ok;n=0;', Saw, 'Rows_Create_InsOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_ModOffNav')]
    procedure Empty_Create_ModOffNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_ModOffNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ModOffNav;no=;note=NEW;nameE=No;set=ok;act=ERR[Page cannot be saved.];n=1;', Saw, 'Empty_Create_ModOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_ModOffNav')]
    procedure Rows_Create_ModOffNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_ModOffNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs ModOffNav;no=;note=NEW;nameE=No;set=ok;act=ERR[Page cannot be saved.];n=1;', Saw, 'Rows_Create_ModOffNav');
    end;
    [Test]
    [HandlerFunctions('HM_RoNav')]
    procedure Empty_Create_RoNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_RoNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=No;cap=PAG OMs RoNav;no=;note=NEW;nameE=No;set=ok;n=1;', Saw, 'Empty_Create_RoNav');
    end;
    [Test]
    [HandlerFunctions('HM_RoNav')]
    procedure Rows_Create_RoNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_RoNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=No;cap=PAG OMs RoNav;no=;note=NEW;nameE=No;set=ok;n=1;', Saw, 'Rows_Create_RoNav');
    end;
    [Test]
    [HandlerFunctions('HM_XFNav')]
    procedure Empty_Create_XFNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_XFNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Empty_Create_XFNav');
    end;
    [Test]
    [HandlerFunctions('HM_XFNav')]
    procedure Rows_Create_XFNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMs Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_XFNav(L) then E('act');
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMs XFNav;no=;note=NEW;nameE=Yes;set=ok;n=1;', Saw, 'Rows_Create_XFNav');
    end;
    [TryFunction] local procedure TPe_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin P.OpenView(); end;
    local procedure R_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTDlg(P) then E('pe'); if not TCap_ErrTDlg(P) then E('cap'); if not TNo_ErrTDlg(P) then E('no'); if not TNote_ErrTDlg(P) then E('note'); if not TNameE_ErrTDlg(P) then E('nameE');
    end;
    local procedure W_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrTDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTDlg(var P: TestPage "PAG OMs ErrTDlg") begin R_ErrTDlg(P); if not TSet_ErrTDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTDlg(var Pg: Page "PAG OMs ErrTDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTDlg(var Pg: Page "PAG OMs ErrTDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin P.OpenView(); end;
    local procedure R_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTCapDlg(P) then E('pe'); if not TCap_ErrTCapDlg(P) then E('cap'); if not TNo_ErrTCapDlg(P) then E('no'); if not TNote_ErrTCapDlg(P) then E('note'); if not TNameE_ErrTCapDlg(P) then E('nameE');
    end;
    local procedure W_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTCapDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrTCapDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTCapDlg(var P: TestPage "PAG OMs ErrTCapDlg") begin R_ErrTCapDlg(P); if not TSet_ErrTCapDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTCapDlg(var Pg: Page "PAG OMs ErrTCapDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTCapDlg(var Pg: Page "PAG OMs ErrTCapDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin P.OpenView(); end;
    local procedure R_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrEDlg(P) then E('pe'); if not TCap_ErrEDlg(P) then E('cap'); if not TNo_ErrEDlg(P) then E('no'); if not TNote_ErrEDlg(P) then E('note'); if not TNameE_ErrEDlg(P) then E('nameE');
    end;
    local procedure W_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrEDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrEDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrEDlg(var P: TestPage "PAG OMs ErrEDlg") begin R_ErrEDlg(P); if not TSet_ErrEDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrEDlg(var Pg: Page "PAG OMs ErrEDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrEDlg(var Pg: Page "PAG OMs ErrEDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin P.OpenView(); end;
    local procedure R_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrECapDlg(P) then E('pe'); if not TCap_ErrECapDlg(P) then E('cap'); if not TNo_ErrECapDlg(P) then E('no'); if not TNote_ErrECapDlg(P) then E('note'); if not TNameE_ErrECapDlg(P) then E('nameE');
    end;
    local procedure W_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrECapDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrECapDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrECapDlg(var P: TestPage "PAG OMs ErrECapDlg") begin R_ErrECapDlg(P); if not TSet_ErrECapDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrECapDlg(var Pg: Page "PAG OMs ErrECapDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrECapDlg(var Pg: Page "PAG OMs ErrECapDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TfDlg(var P: TestPage "PAG OMs TfDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TfDlg(var P: TestPage "PAG OMs TfDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TfDlg(var P: TestPage "PAG OMs TfDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TfDlg(var P: TestPage "PAG OMs TfDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TfDlg(var P: TestPage "PAG OMs TfDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TfDlg(var P: TestPage "PAG OMs TfDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TfDlg(var P: TestPage "PAG OMs TfDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TfDlg(var P: TestPage "PAG OMs TfDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TfDlg(var P: TestPage "PAG OMs TfDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TfDlg(var P: TestPage "PAG OMs TfDlg") begin P.OpenView(); end;
    local procedure R_TfDlg(var P: TestPage "PAG OMs TfDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TfDlg(P) then E('pe'); if not TCap_TfDlg(P) then E('cap'); if not TNo_TfDlg(P) then E('no'); if not TNote_TfDlg(P) then E('note'); if not TNameE_TfDlg(P) then E('nameE');
    end;
    local procedure W_TfDlg(var P: TestPage "PAG OMs TfDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TfDlg(P) then E('set') else S('set', 'ok'); if not TClose_TfDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TfDlg(var P: TestPage "PAG OMs TfDlg") begin R_TfDlg(P); if not TSet_TfDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TfDlg(var Pg: Page "PAG OMs TfDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TfDlg(var Pg: Page "PAG OMs TfDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin P.OpenView(); end;
    local procedure R_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TfCapDlg(P) then E('pe'); if not TCap_TfCapDlg(P) then E('cap'); if not TNo_TfCapDlg(P) then E('no'); if not TNote_TfCapDlg(P) then E('note'); if not TNameE_TfCapDlg(P) then E('nameE');
    end;
    local procedure W_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TfCapDlg(P) then E('set') else S('set', 'ok'); if not TClose_TfCapDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TfCapDlg(var P: TestPage "PAG OMs TfCapDlg") begin R_TfCapDlg(P); if not TSet_TfCapDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TfCapDlg(var Pg: Page "PAG OMs TfCapDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TfCapDlg(var Pg: Page "PAG OMs TfCapDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin P.OpenView(); end;
    local procedure R_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTInsOffDlg(P) then E('pe'); if not TCap_ErrTInsOffDlg(P) then E('cap'); if not TNo_ErrTInsOffDlg(P) then E('no'); if not TNote_ErrTInsOffDlg(P) then E('note'); if not TNameE_ErrTInsOffDlg(P) then E('nameE');
    end;
    local procedure W_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTInsOffDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrTInsOffDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTInsOffDlg(var P: TestPage "PAG OMs ErrTInsOffDlg") begin R_ErrTInsOffDlg(P); if not TSet_ErrTInsOffDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTInsOffDlg(var Pg: Page "PAG OMs ErrTInsOffDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTInsOffDlg(var Pg: Page "PAG OMs ErrTInsOffDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin P.OpenView(); end;
    local procedure R_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTModOffDlg(P) then E('pe'); if not TCap_ErrTModOffDlg(P) then E('cap'); if not TNo_ErrTModOffDlg(P) then E('no'); if not TNote_ErrTModOffDlg(P) then E('note'); if not TNameE_ErrTModOffDlg(P) then E('nameE');
    end;
    local procedure W_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTModOffDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrTModOffDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTModOffDlg(var P: TestPage "PAG OMs ErrTModOffDlg") begin R_ErrTModOffDlg(P); if not TSet_ErrTModOffDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTModOffDlg(var Pg: Page "PAG OMs ErrTModOffDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTModOffDlg(var Pg: Page "PAG OMs ErrTModOffDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin P.OpenView(); end;
    local procedure R_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTRoDlg(P) then E('pe'); if not TCap_ErrTRoDlg(P) then E('cap'); if not TNo_ErrTRoDlg(P) then E('no'); if not TNote_ErrTRoDlg(P) then E('note'); if not TNameE_ErrTRoDlg(P) then E('nameE');
    end;
    local procedure W_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTRoDlg(P) then E('set') else S('set', 'ok'); if not TClose_ErrTRoDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTRoDlg(var P: TestPage "PAG OMs ErrTRoDlg") begin R_ErrTRoDlg(P); if not TSet_ErrTRoDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTRoDlg(var Pg: Page "PAG OMs ErrTRoDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTRoDlg(var Pg: Page "PAG OMs ErrTRoDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_SubDlg(var P: TestPage "PAG OMs SubDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_SubDlg(var P: TestPage "PAG OMs SubDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_SubDlg(var P: TestPage "PAG OMs SubDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_SubDlg(var P: TestPage "PAG OMs SubDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_SubDlg(var P: TestPage "PAG OMs SubDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_SubDlg(var P: TestPage "PAG OMs SubDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_SubDlg(var P: TestPage "PAG OMs SubDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_SubDlg(var P: TestPage "PAG OMs SubDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_SubDlg(var P: TestPage "PAG OMs SubDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_SubDlg(var P: TestPage "PAG OMs SubDlg") begin P.OpenView(); end;
    local procedure R_SubDlg(var P: TestPage "PAG OMs SubDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_SubDlg(P) then E('pe'); if not TCap_SubDlg(P) then E('cap'); if not TNo_SubDlg(P) then E('no'); if not TNote_SubDlg(P) then E('note'); if not TNameE_SubDlg(P) then E('nameE');
    end;
    local procedure W_SubDlg(var P: TestPage "PAG OMs SubDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_SubDlg(P) then E('set') else S('set', 'ok'); if not TClose_SubDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_SubDlg(var P: TestPage "PAG OMs SubDlg") begin R_SubDlg(P); if not TSet_SubDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_SubDlg(var Pg: Page "PAG OMs SubDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_SubDlg(var Pg: Page "PAG OMs SubDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin P.OpenView(); end;
    local procedure R_XErrDlg(var P: TestPage "PAG OMs XErrDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_XErrDlg(P) then E('pe'); if not TCap_XErrDlg(P) then E('cap'); if not TNo_XErrDlg(P) then E('no'); if not TNote_XErrDlg(P) then E('note'); if not TNameE_XErrDlg(P) then E('nameE');
    end;
    local procedure W_XErrDlg(var P: TestPage "PAG OMs XErrDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_XErrDlg(P) then E('set') else S('set', 'ok'); if not TClose_XErrDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_XErrDlg(var P: TestPage "PAG OMs XErrDlg") begin R_XErrDlg(P); if not TSet_XErrDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_XErrDlg(var Pg: Page "PAG OMs XErrDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_XErrDlg(var Pg: Page "PAG OMs XErrDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin P.OpenView(); end;
    local procedure R_ErrTNav(var P: TestPage "PAG OMs ErrTNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTNav(P) then E('pe'); if not TCap_ErrTNav(P) then E('cap'); if not TNo_ErrTNav(P) then E('no'); if not TNote_ErrTNav(P) then E('note'); if not TNameE_ErrTNav(P) then E('nameE');
    end;
    local procedure W_ErrTNav(var P: TestPage "PAG OMs ErrTNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrTNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTNav(var P: TestPage "PAG OMs ErrTNav") begin R_ErrTNav(P); if not TSet_ErrTNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTNav(var Pg: Page "PAG OMs ErrTNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTNav(var Pg: Page "PAG OMs ErrTNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin P.OpenView(); end;
    local procedure R_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTCapNav(P) then E('pe'); if not TCap_ErrTCapNav(P) then E('cap'); if not TNo_ErrTCapNav(P) then E('no'); if not TNote_ErrTCapNav(P) then E('note'); if not TNameE_ErrTCapNav(P) then E('nameE');
    end;
    local procedure W_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTCapNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrTCapNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTCapNav(var P: TestPage "PAG OMs ErrTCapNav") begin R_ErrTCapNav(P); if not TSet_ErrTCapNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTCapNav(var Pg: Page "PAG OMs ErrTCapNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTCapNav(var Pg: Page "PAG OMs ErrTCapNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrENav(var P: TestPage "PAG OMs ErrENav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrENav(var P: TestPage "PAG OMs ErrENav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrENav(var P: TestPage "PAG OMs ErrENav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrENav(var P: TestPage "PAG OMs ErrENav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrENav(var P: TestPage "PAG OMs ErrENav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrENav(var P: TestPage "PAG OMs ErrENav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrENav(var P: TestPage "PAG OMs ErrENav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrENav(var P: TestPage "PAG OMs ErrENav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrENav(var P: TestPage "PAG OMs ErrENav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrENav(var P: TestPage "PAG OMs ErrENav") begin P.OpenView(); end;
    local procedure R_ErrENav(var P: TestPage "PAG OMs ErrENav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrENav(P) then E('pe'); if not TCap_ErrENav(P) then E('cap'); if not TNo_ErrENav(P) then E('no'); if not TNote_ErrENav(P) then E('note'); if not TNameE_ErrENav(P) then E('nameE');
    end;
    local procedure W_ErrENav(var P: TestPage "PAG OMs ErrENav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrENav(P) then E('set') else S('set', 'ok'); if not TClose_ErrENav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrENav(var P: TestPage "PAG OMs ErrENav") begin R_ErrENav(P); if not TSet_ErrENav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrENav(var Pg: Page "PAG OMs ErrENav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrENav(var Pg: Page "PAG OMs ErrENav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin P.OpenView(); end;
    local procedure R_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrECapNav(P) then E('pe'); if not TCap_ErrECapNav(P) then E('cap'); if not TNo_ErrECapNav(P) then E('no'); if not TNote_ErrECapNav(P) then E('note'); if not TNameE_ErrECapNav(P) then E('nameE');
    end;
    local procedure W_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrECapNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrECapNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrECapNav(var P: TestPage "PAG OMs ErrECapNav") begin R_ErrECapNav(P); if not TSet_ErrECapNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrECapNav(var Pg: Page "PAG OMs ErrECapNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrECapNav(var Pg: Page "PAG OMs ErrECapNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TfNav(var P: TestPage "PAG OMs TfNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TfNav(var P: TestPage "PAG OMs TfNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TfNav(var P: TestPage "PAG OMs TfNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TfNav(var P: TestPage "PAG OMs TfNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TfNav(var P: TestPage "PAG OMs TfNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TfNav(var P: TestPage "PAG OMs TfNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TfNav(var P: TestPage "PAG OMs TfNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TfNav(var P: TestPage "PAG OMs TfNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TfNav(var P: TestPage "PAG OMs TfNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TfNav(var P: TestPage "PAG OMs TfNav") begin P.OpenView(); end;
    local procedure R_TfNav(var P: TestPage "PAG OMs TfNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TfNav(P) then E('pe'); if not TCap_TfNav(P) then E('cap'); if not TNo_TfNav(P) then E('no'); if not TNote_TfNav(P) then E('note'); if not TNameE_TfNav(P) then E('nameE');
    end;
    local procedure W_TfNav(var P: TestPage "PAG OMs TfNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TfNav(P) then E('set') else S('set', 'ok'); if not TClose_TfNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TfNav(var P: TestPage "PAG OMs TfNav") begin R_TfNav(P); if not TSet_TfNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TfNav(var Pg: Page "PAG OMs TfNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TfNav(var Pg: Page "PAG OMs TfNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin P.OpenView(); end;
    local procedure R_TfCapNav(var P: TestPage "PAG OMs TfCapNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TfCapNav(P) then E('pe'); if not TCap_TfCapNav(P) then E('cap'); if not TNo_TfCapNav(P) then E('no'); if not TNote_TfCapNav(P) then E('note'); if not TNameE_TfCapNav(P) then E('nameE');
    end;
    local procedure W_TfCapNav(var P: TestPage "PAG OMs TfCapNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TfCapNav(P) then E('set') else S('set', 'ok'); if not TClose_TfCapNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TfCapNav(var P: TestPage "PAG OMs TfCapNav") begin R_TfCapNav(P); if not TSet_TfCapNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TfCapNav(var Pg: Page "PAG OMs TfCapNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TfCapNav(var Pg: Page "PAG OMs TfCapNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin P.OpenView(); end;
    local procedure R_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTInsOffNav(P) then E('pe'); if not TCap_ErrTInsOffNav(P) then E('cap'); if not TNo_ErrTInsOffNav(P) then E('no'); if not TNote_ErrTInsOffNav(P) then E('note'); if not TNameE_ErrTInsOffNav(P) then E('nameE');
    end;
    local procedure W_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTInsOffNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrTInsOffNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTInsOffNav(var P: TestPage "PAG OMs ErrTInsOffNav") begin R_ErrTInsOffNav(P); if not TSet_ErrTInsOffNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTInsOffNav(var Pg: Page "PAG OMs ErrTInsOffNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTInsOffNav(var Pg: Page "PAG OMs ErrTInsOffNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin P.OpenView(); end;
    local procedure R_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTModOffNav(P) then E('pe'); if not TCap_ErrTModOffNav(P) then E('cap'); if not TNo_ErrTModOffNav(P) then E('no'); if not TNote_ErrTModOffNav(P) then E('note'); if not TNameE_ErrTModOffNav(P) then E('nameE');
    end;
    local procedure W_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTModOffNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrTModOffNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTModOffNav(var P: TestPage "PAG OMs ErrTModOffNav") begin R_ErrTModOffNav(P); if not TSet_ErrTModOffNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTModOffNav(var Pg: Page "PAG OMs ErrTModOffNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTModOffNav(var Pg: Page "PAG OMs ErrTModOffNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin P.OpenView(); end;
    local procedure R_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ErrTRoNav(P) then E('pe'); if not TCap_ErrTRoNav(P) then E('cap'); if not TNo_ErrTRoNav(P) then E('no'); if not TNote_ErrTRoNav(P) then E('note'); if not TNameE_ErrTRoNav(P) then E('nameE');
    end;
    local procedure W_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ErrTRoNav(P) then E('set') else S('set', 'ok'); if not TClose_ErrTRoNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ErrTRoNav(var P: TestPage "PAG OMs ErrTRoNav") begin R_ErrTRoNav(P); if not TSet_ErrTRoNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ErrTRoNav(var Pg: Page "PAG OMs ErrTRoNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ErrTRoNav(var Pg: Page "PAG OMs ErrTRoNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_SubNav(var P: TestPage "PAG OMs SubNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_SubNav(var P: TestPage "PAG OMs SubNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_SubNav(var P: TestPage "PAG OMs SubNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_SubNav(var P: TestPage "PAG OMs SubNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_SubNav(var P: TestPage "PAG OMs SubNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_SubNav(var P: TestPage "PAG OMs SubNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_SubNav(var P: TestPage "PAG OMs SubNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_SubNav(var P: TestPage "PAG OMs SubNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_SubNav(var P: TestPage "PAG OMs SubNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_SubNav(var P: TestPage "PAG OMs SubNav") begin P.OpenView(); end;
    local procedure R_SubNav(var P: TestPage "PAG OMs SubNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_SubNav(P) then E('pe'); if not TCap_SubNav(P) then E('cap'); if not TNo_SubNav(P) then E('no'); if not TNote_SubNav(P) then E('note'); if not TNameE_SubNav(P) then E('nameE');
    end;
    local procedure W_SubNav(var P: TestPage "PAG OMs SubNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_SubNav(P) then E('set') else S('set', 'ok'); if not TClose_SubNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_SubNav(var P: TestPage "PAG OMs SubNav") begin R_SubNav(P); if not TSet_SubNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_SubNav(var Pg: Page "PAG OMs SubNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_SubNav(var Pg: Page "PAG OMs SubNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_XErrNav(var P: TestPage "PAG OMs XErrNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_XErrNav(var P: TestPage "PAG OMs XErrNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_XErrNav(var P: TestPage "PAG OMs XErrNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_XErrNav(var P: TestPage "PAG OMs XErrNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_XErrNav(var P: TestPage "PAG OMs XErrNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_XErrNav(var P: TestPage "PAG OMs XErrNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_XErrNav(var P: TestPage "PAG OMs XErrNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_XErrNav(var P: TestPage "PAG OMs XErrNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_XErrNav(var P: TestPage "PAG OMs XErrNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_XErrNav(var P: TestPage "PAG OMs XErrNav") begin P.OpenView(); end;
    local procedure R_XErrNav(var P: TestPage "PAG OMs XErrNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_XErrNav(P) then E('pe'); if not TCap_XErrNav(P) then E('cap'); if not TNo_XErrNav(P) then E('no'); if not TNote_XErrNav(P) then E('note'); if not TNameE_XErrNav(P) then E('nameE');
    end;
    local procedure W_XErrNav(var P: TestPage "PAG OMs XErrNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_XErrNav(P) then E('set') else S('set', 'ok'); if not TClose_XErrNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_XErrNav(var P: TestPage "PAG OMs XErrNav") begin R_XErrNav(P); if not TSet_XErrNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_XErrNav(var Pg: Page "PAG OMs XErrNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_XErrNav(var Pg: Page "PAG OMs XErrNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_StvDlg(var P: TestPage "PAG OMs StvDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_StvDlg(var P: TestPage "PAG OMs StvDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_StvDlg(var P: TestPage "PAG OMs StvDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_StvDlg(var P: TestPage "PAG OMs StvDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_StvDlg(var P: TestPage "PAG OMs StvDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_StvDlg(var P: TestPage "PAG OMs StvDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_StvDlg(var P: TestPage "PAG OMs StvDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_StvDlg(var P: TestPage "PAG OMs StvDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_StvDlg(var P: TestPage "PAG OMs StvDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_StvDlg(var P: TestPage "PAG OMs StvDlg") begin P.OpenView(); end;
    local procedure R_StvDlg(var P: TestPage "PAG OMs StvDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_StvDlg(P) then E('pe'); if not TCap_StvDlg(P) then E('cap'); if not TNo_StvDlg(P) then E('no'); if not TNote_StvDlg(P) then E('note'); if not TNameE_StvDlg(P) then E('nameE');
    end;
    local procedure W_StvDlg(var P: TestPage "PAG OMs StvDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_StvDlg(P) then E('set') else S('set', 'ok'); if not TClose_StvDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_StvDlg(var P: TestPage "PAG OMs StvDlg") begin R_StvDlg(P); if not TSet_StvDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_StvDlg(var Pg: Page "PAG OMs StvDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_StvDlg(var Pg: Page "PAG OMs StvDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_FltDlg(var P: TestPage "PAG OMs FltDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_FltDlg(var P: TestPage "PAG OMs FltDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_FltDlg(var P: TestPage "PAG OMs FltDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_FltDlg(var P: TestPage "PAG OMs FltDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_FltDlg(var P: TestPage "PAG OMs FltDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FltDlg(var P: TestPage "PAG OMs FltDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FltDlg(var P: TestPage "PAG OMs FltDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_FltDlg(var P: TestPage "PAG OMs FltDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FltDlg(var P: TestPage "PAG OMs FltDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FltDlg(var P: TestPage "PAG OMs FltDlg") begin P.OpenView(); end;
    local procedure R_FltDlg(var P: TestPage "PAG OMs FltDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_FltDlg(P) then E('pe'); if not TCap_FltDlg(P) then E('cap'); if not TNo_FltDlg(P) then E('no'); if not TNote_FltDlg(P) then E('note'); if not TNameE_FltDlg(P) then E('nameE');
    end;
    local procedure W_FltDlg(var P: TestPage "PAG OMs FltDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FltDlg(P) then E('set') else S('set', 'ok'); if not TClose_FltDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_FltDlg(var P: TestPage "PAG OMs FltDlg") begin R_FltDlg(P); if not TSet_FltDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_FltDlg(var Pg: Page "PAG OMs FltDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FltDlg(var Pg: Page "PAG OMs FltDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin P.OpenView(); end;
    local procedure R_TmpDlg(var P: TestPage "PAG OMs TmpDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TmpDlg(P) then E('pe'); if not TCap_TmpDlg(P) then E('cap'); if not TNo_TmpDlg(P) then E('no'); if not TNote_TmpDlg(P) then E('note'); if not TNameE_TmpDlg(P) then E('nameE');
    end;
    local procedure W_TmpDlg(var P: TestPage "PAG OMs TmpDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TmpDlg(P) then E('set') else S('set', 'ok'); if not TClose_TmpDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TmpDlg(var P: TestPage "PAG OMs TmpDlg") begin R_TmpDlg(P); if not TSet_TmpDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TmpDlg(var Pg: Page "PAG OMs TmpDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TmpDlg(var Pg: Page "PAG OMs TmpDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_PartDlg(var P: TestPage "PAG OMs PartDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_PartDlg(var P: TestPage "PAG OMs PartDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_PartDlg(var P: TestPage "PAG OMs PartDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_PartDlg(var P: TestPage "PAG OMs PartDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_PartDlg(var P: TestPage "PAG OMs PartDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_PartDlg(var P: TestPage "PAG OMs PartDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_PartDlg(var P: TestPage "PAG OMs PartDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_PartDlg(var P: TestPage "PAG OMs PartDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_PartDlg(var P: TestPage "PAG OMs PartDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_PartDlg(var P: TestPage "PAG OMs PartDlg") begin P.OpenView(); end;
    local procedure R_PartDlg(var P: TestPage "PAG OMs PartDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_PartDlg(P) then E('pe'); if not TCap_PartDlg(P) then E('cap'); if not TNo_PartDlg(P) then E('no'); if not TNote_PartDlg(P) then E('note'); if not TNameE_PartDlg(P) then E('nameE');
    end;
    local procedure W_PartDlg(var P: TestPage "PAG OMs PartDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_PartDlg(P) then E('set') else S('set', 'ok'); if not TClose_PartDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_PartDlg(var P: TestPage "PAG OMs PartDlg") begin R_PartDlg(P); if not TSet_PartDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_PartDlg(var Pg: Page "PAG OMs PartDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_PartDlg(var Pg: Page "PAG OMs PartDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_DelDlg(var P: TestPage "PAG OMs DelDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_DelDlg(var P: TestPage "PAG OMs DelDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_DelDlg(var P: TestPage "PAG OMs DelDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_DelDlg(var P: TestPage "PAG OMs DelDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_DelDlg(var P: TestPage "PAG OMs DelDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DelDlg(var P: TestPage "PAG OMs DelDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DelDlg(var P: TestPage "PAG OMs DelDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_DelDlg(var P: TestPage "PAG OMs DelDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DelDlg(var P: TestPage "PAG OMs DelDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DelDlg(var P: TestPage "PAG OMs DelDlg") begin P.OpenView(); end;
    local procedure R_DelDlg(var P: TestPage "PAG OMs DelDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_DelDlg(P) then E('pe'); if not TCap_DelDlg(P) then E('cap'); if not TNo_DelDlg(P) then E('no'); if not TNote_DelDlg(P) then E('note'); if not TNameE_DelDlg(P) then E('nameE');
    end;
    local procedure W_DelDlg(var P: TestPage "PAG OMs DelDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DelDlg(P) then E('set') else S('set', 'ok'); if not TClose_DelDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_DelDlg(var P: TestPage "PAG OMs DelDlg") begin R_DelDlg(P); if not TSet_DelDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_DelDlg(var Pg: Page "PAG OMs DelDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DelDlg(var Pg: Page "PAG OMs DelDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_RepDlg(var P: TestPage "PAG OMs RepDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_RepDlg(var P: TestPage "PAG OMs RepDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_RepDlg(var P: TestPage "PAG OMs RepDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_RepDlg(var P: TestPage "PAG OMs RepDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_RepDlg(var P: TestPage "PAG OMs RepDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RepDlg(var P: TestPage "PAG OMs RepDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RepDlg(var P: TestPage "PAG OMs RepDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_RepDlg(var P: TestPage "PAG OMs RepDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RepDlg(var P: TestPage "PAG OMs RepDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RepDlg(var P: TestPage "PAG OMs RepDlg") begin P.OpenView(); end;
    local procedure R_RepDlg(var P: TestPage "PAG OMs RepDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_RepDlg(P) then E('pe'); if not TCap_RepDlg(P) then E('cap'); if not TNo_RepDlg(P) then E('no'); if not TNote_RepDlg(P) then E('note'); if not TNameE_RepDlg(P) then E('nameE');
    end;
    local procedure W_RepDlg(var P: TestPage "PAG OMs RepDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RepDlg(P) then E('set') else S('set', 'ok'); if not TClose_RepDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_RepDlg(var P: TestPage "PAG OMs RepDlg") begin R_RepDlg(P); if not TSet_RepDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_RepDlg(var Pg: Page "PAG OMs RepDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RepDlg(var Pg: Page "PAG OMs RepDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_StvNav(var P: TestPage "PAG OMs StvNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_StvNav(var P: TestPage "PAG OMs StvNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_StvNav(var P: TestPage "PAG OMs StvNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_StvNav(var P: TestPage "PAG OMs StvNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_StvNav(var P: TestPage "PAG OMs StvNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_StvNav(var P: TestPage "PAG OMs StvNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_StvNav(var P: TestPage "PAG OMs StvNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_StvNav(var P: TestPage "PAG OMs StvNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_StvNav(var P: TestPage "PAG OMs StvNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_StvNav(var P: TestPage "PAG OMs StvNav") begin P.OpenView(); end;
    local procedure R_StvNav(var P: TestPage "PAG OMs StvNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_StvNav(P) then E('pe'); if not TCap_StvNav(P) then E('cap'); if not TNo_StvNav(P) then E('no'); if not TNote_StvNav(P) then E('note'); if not TNameE_StvNav(P) then E('nameE');
    end;
    local procedure W_StvNav(var P: TestPage "PAG OMs StvNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_StvNav(P) then E('set') else S('set', 'ok'); if not TClose_StvNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_StvNav(var P: TestPage "PAG OMs StvNav") begin R_StvNav(P); if not TSet_StvNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_StvNav(var Pg: Page "PAG OMs StvNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_StvNav(var Pg: Page "PAG OMs StvNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_FltNav(var P: TestPage "PAG OMs FltNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_FltNav(var P: TestPage "PAG OMs FltNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_FltNav(var P: TestPage "PAG OMs FltNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_FltNav(var P: TestPage "PAG OMs FltNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_FltNav(var P: TestPage "PAG OMs FltNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FltNav(var P: TestPage "PAG OMs FltNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FltNav(var P: TestPage "PAG OMs FltNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_FltNav(var P: TestPage "PAG OMs FltNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FltNav(var P: TestPage "PAG OMs FltNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FltNav(var P: TestPage "PAG OMs FltNav") begin P.OpenView(); end;
    local procedure R_FltNav(var P: TestPage "PAG OMs FltNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_FltNav(P) then E('pe'); if not TCap_FltNav(P) then E('cap'); if not TNo_FltNav(P) then E('no'); if not TNote_FltNav(P) then E('note'); if not TNameE_FltNav(P) then E('nameE');
    end;
    local procedure W_FltNav(var P: TestPage "PAG OMs FltNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FltNav(P) then E('set') else S('set', 'ok'); if not TClose_FltNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_FltNav(var P: TestPage "PAG OMs FltNav") begin R_FltNav(P); if not TSet_FltNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_FltNav(var Pg: Page "PAG OMs FltNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FltNav(var Pg: Page "PAG OMs FltNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_TmpNav(var P: TestPage "PAG OMs TmpNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_TmpNav(var P: TestPage "PAG OMs TmpNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_TmpNav(var P: TestPage "PAG OMs TmpNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_TmpNav(var P: TestPage "PAG OMs TmpNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_TmpNav(var P: TestPage "PAG OMs TmpNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_TmpNav(var P: TestPage "PAG OMs TmpNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_TmpNav(var P: TestPage "PAG OMs TmpNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_TmpNav(var P: TestPage "PAG OMs TmpNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_TmpNav(var P: TestPage "PAG OMs TmpNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_TmpNav(var P: TestPage "PAG OMs TmpNav") begin P.OpenView(); end;
    local procedure R_TmpNav(var P: TestPage "PAG OMs TmpNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_TmpNav(P) then E('pe'); if not TCap_TmpNav(P) then E('cap'); if not TNo_TmpNav(P) then E('no'); if not TNote_TmpNav(P) then E('note'); if not TNameE_TmpNav(P) then E('nameE');
    end;
    local procedure W_TmpNav(var P: TestPage "PAG OMs TmpNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_TmpNav(P) then E('set') else S('set', 'ok'); if not TClose_TmpNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_TmpNav(var P: TestPage "PAG OMs TmpNav") begin R_TmpNav(P); if not TSet_TmpNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_TmpNav(var Pg: Page "PAG OMs TmpNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_TmpNav(var Pg: Page "PAG OMs TmpNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_PartNav(var P: TestPage "PAG OMs PartNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_PartNav(var P: TestPage "PAG OMs PartNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_PartNav(var P: TestPage "PAG OMs PartNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_PartNav(var P: TestPage "PAG OMs PartNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_PartNav(var P: TestPage "PAG OMs PartNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_PartNav(var P: TestPage "PAG OMs PartNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_PartNav(var P: TestPage "PAG OMs PartNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_PartNav(var P: TestPage "PAG OMs PartNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_PartNav(var P: TestPage "PAG OMs PartNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_PartNav(var P: TestPage "PAG OMs PartNav") begin P.OpenView(); end;
    local procedure R_PartNav(var P: TestPage "PAG OMs PartNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_PartNav(P) then E('pe'); if not TCap_PartNav(P) then E('cap'); if not TNo_PartNav(P) then E('no'); if not TNote_PartNav(P) then E('note'); if not TNameE_PartNav(P) then E('nameE');
    end;
    local procedure W_PartNav(var P: TestPage "PAG OMs PartNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_PartNav(P) then E('set') else S('set', 'ok'); if not TClose_PartNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_PartNav(var P: TestPage "PAG OMs PartNav") begin R_PartNav(P); if not TSet_PartNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_PartNav(var Pg: Page "PAG OMs PartNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_PartNav(var Pg: Page "PAG OMs PartNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_DelNav(var P: TestPage "PAG OMs DelNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_DelNav(var P: TestPage "PAG OMs DelNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_DelNav(var P: TestPage "PAG OMs DelNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_DelNav(var P: TestPage "PAG OMs DelNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_DelNav(var P: TestPage "PAG OMs DelNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DelNav(var P: TestPage "PAG OMs DelNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DelNav(var P: TestPage "PAG OMs DelNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_DelNav(var P: TestPage "PAG OMs DelNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DelNav(var P: TestPage "PAG OMs DelNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DelNav(var P: TestPage "PAG OMs DelNav") begin P.OpenView(); end;
    local procedure R_DelNav(var P: TestPage "PAG OMs DelNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_DelNav(P) then E('pe'); if not TCap_DelNav(P) then E('cap'); if not TNo_DelNav(P) then E('no'); if not TNote_DelNav(P) then E('note'); if not TNameE_DelNav(P) then E('nameE');
    end;
    local procedure W_DelNav(var P: TestPage "PAG OMs DelNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DelNav(P) then E('set') else S('set', 'ok'); if not TClose_DelNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_DelNav(var P: TestPage "PAG OMs DelNav") begin R_DelNav(P); if not TSet_DelNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_DelNav(var Pg: Page "PAG OMs DelNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DelNav(var Pg: Page "PAG OMs DelNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_RepNav(var P: TestPage "PAG OMs RepNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_RepNav(var P: TestPage "PAG OMs RepNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_RepNav(var P: TestPage "PAG OMs RepNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_RepNav(var P: TestPage "PAG OMs RepNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_RepNav(var P: TestPage "PAG OMs RepNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RepNav(var P: TestPage "PAG OMs RepNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RepNav(var P: TestPage "PAG OMs RepNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_RepNav(var P: TestPage "PAG OMs RepNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RepNav(var P: TestPage "PAG OMs RepNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RepNav(var P: TestPage "PAG OMs RepNav") begin P.OpenView(); end;
    local procedure R_RepNav(var P: TestPage "PAG OMs RepNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_RepNav(P) then E('pe'); if not TCap_RepNav(P) then E('cap'); if not TNo_RepNav(P) then E('no'); if not TNote_RepNav(P) then E('note'); if not TNameE_RepNav(P) then E('nameE');
    end;
    local procedure W_RepNav(var P: TestPage "PAG OMs RepNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RepNav(P) then E('set') else S('set', 'ok'); if not TClose_RepNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_RepNav(var P: TestPage "PAG OMs RepNav") begin R_RepNav(P); if not TSet_RepNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_RepNav(var Pg: Page "PAG OMs RepNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RepNav(var Pg: Page "PAG OMs RepNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_XFDlg(var P: TestPage "PAG OMs XFDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_XFDlg(var P: TestPage "PAG OMs XFDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_XFDlg(var P: TestPage "PAG OMs XFDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_XFDlg(var P: TestPage "PAG OMs XFDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_XFDlg(var P: TestPage "PAG OMs XFDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_XFDlg(var P: TestPage "PAG OMs XFDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_XFDlg(var P: TestPage "PAG OMs XFDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_XFDlg(var P: TestPage "PAG OMs XFDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_XFDlg(var P: TestPage "PAG OMs XFDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_XFDlg(var P: TestPage "PAG OMs XFDlg") begin P.OpenView(); end;
    local procedure R_XFDlg(var P: TestPage "PAG OMs XFDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_XFDlg(P) then E('pe'); if not TCap_XFDlg(P) then E('cap'); if not TNo_XFDlg(P) then E('no'); if not TNote_XFDlg(P) then E('note'); if not TNameE_XFDlg(P) then E('nameE');
    end;
    local procedure W_XFDlg(var P: TestPage "PAG OMs XFDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_XFDlg(P) then E('set') else S('set', 'ok'); if not TClose_XFDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_XFDlg(var P: TestPage "PAG OMs XFDlg") begin R_XFDlg(P); if not TSet_XFDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_XFDlg(var Pg: Page "PAG OMs XFDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_XFDlg(var Pg: Page "PAG OMs XFDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_XFNav(var P: TestPage "PAG OMs XFNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_XFNav(var P: TestPage "PAG OMs XFNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_XFNav(var P: TestPage "PAG OMs XFNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_XFNav(var P: TestPage "PAG OMs XFNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_XFNav(var P: TestPage "PAG OMs XFNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_XFNav(var P: TestPage "PAG OMs XFNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_XFNav(var P: TestPage "PAG OMs XFNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_XFNav(var P: TestPage "PAG OMs XFNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_XFNav(var P: TestPage "PAG OMs XFNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_XFNav(var P: TestPage "PAG OMs XFNav") begin P.OpenView(); end;
    local procedure R_XFNav(var P: TestPage "PAG OMs XFNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_XFNav(P) then E('pe'); if not TCap_XFNav(P) then E('cap'); if not TNo_XFNav(P) then E('no'); if not TNote_XFNav(P) then E('note'); if not TNameE_XFNav(P) then E('nameE');
    end;
    local procedure W_XFNav(var P: TestPage "PAG OMs XFNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_XFNav(P) then E('set') else S('set', 'ok'); if not TClose_XFNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_XFNav(var P: TestPage "PAG OMs XFNav") begin R_XFNav(P); if not TSet_XFNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_XFNav(var Pg: Page "PAG OMs XFNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_XFNav(var Pg: Page "PAG OMs XFNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TPe_Dlg(var P: TestPage "PAG OMs Dlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_Dlg(var P: TestPage "PAG OMs Dlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_Dlg(var P: TestPage "PAG OMs Dlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_Dlg(var P: TestPage "PAG OMs Dlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_Dlg(var P: TestPage "PAG OMs Dlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_Dlg(var P: TestPage "PAG OMs Dlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_Dlg(var P: TestPage "PAG OMs Dlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_Dlg(var P: TestPage "PAG OMs Dlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_Dlg(var P: TestPage "PAG OMs Dlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_Dlg(var P: TestPage "PAG OMs Dlg") begin P.OpenView(); end;
    local procedure R_Dlg(var P: TestPage "PAG OMs Dlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_Dlg(P) then E('pe'); if not TCap_Dlg(P) then E('cap'); if not TNo_Dlg(P) then E('no'); if not TNote_Dlg(P) then E('note'); if not TNameE_Dlg(P) then E('nameE');
    end;
    local procedure W_Dlg(var P: TestPage "PAG OMs Dlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_Dlg(P) then E('set') else S('set', 'ok'); if not TClose_Dlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_Dlg(var P: TestPage "PAG OMs Dlg") begin R_Dlg(P); if not TSet_Dlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_Dlg(var Pg: Page "PAG OMs Dlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_Dlg(var Pg: Page "PAG OMs Dlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_Dlg(var L: TestPage "PAG OMs Launch") begin L.ADlg.Invoke(); end;
    [TryFunction] local procedure TPe_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin P.OpenView(); end;
    local procedure R_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_InsOffDlg(P) then E('pe'); if not TCap_InsOffDlg(P) then E('cap'); if not TNo_InsOffDlg(P) then E('no'); if not TNote_InsOffDlg(P) then E('note'); if not TNameE_InsOffDlg(P) then E('nameE');
    end;
    local procedure W_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_InsOffDlg(P) then E('set') else S('set', 'ok'); if not TClose_InsOffDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_InsOffDlg(var P: TestPage "PAG OMs InsOffDlg") begin R_InsOffDlg(P); if not TSet_InsOffDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_InsOffDlg(var Pg: Page "PAG OMs InsOffDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_InsOffDlg(var Pg: Page "PAG OMs InsOffDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_InsOffDlg(var L: TestPage "PAG OMs Launch") begin L.AInsOffDlg.Invoke(); end;
    [TryFunction] local procedure TPe_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin P.OpenView(); end;
    local procedure R_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ModOffDlg(P) then E('pe'); if not TCap_ModOffDlg(P) then E('cap'); if not TNo_ModOffDlg(P) then E('no'); if not TNote_ModOffDlg(P) then E('note'); if not TNameE_ModOffDlg(P) then E('nameE');
    end;
    local procedure W_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ModOffDlg(P) then E('set') else S('set', 'ok'); if not TClose_ModOffDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ModOffDlg(var P: TestPage "PAG OMs ModOffDlg") begin R_ModOffDlg(P); if not TSet_ModOffDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ModOffDlg(var Pg: Page "PAG OMs ModOffDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ModOffDlg(var Pg: Page "PAG OMs ModOffDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_ModOffDlg(var L: TestPage "PAG OMs Launch") begin L.AModOffDlg.Invoke(); end;
    [TryFunction] local procedure TPe_RoDlg(var P: TestPage "PAG OMs RoDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_RoDlg(var P: TestPage "PAG OMs RoDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_RoDlg(var P: TestPage "PAG OMs RoDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_RoDlg(var P: TestPage "PAG OMs RoDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_RoDlg(var P: TestPage "PAG OMs RoDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RoDlg(var P: TestPage "PAG OMs RoDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RoDlg(var P: TestPage "PAG OMs RoDlg") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_RoDlg(var P: TestPage "PAG OMs RoDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RoDlg(var P: TestPage "PAG OMs RoDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RoDlg(var P: TestPage "PAG OMs RoDlg") begin P.OpenView(); end;
    local procedure R_RoDlg(var P: TestPage "PAG OMs RoDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_RoDlg(P) then E('pe'); if not TCap_RoDlg(P) then E('cap'); if not TNo_RoDlg(P) then E('no'); if not TNote_RoDlg(P) then E('note'); if not TNameE_RoDlg(P) then E('nameE');
    end;
    local procedure W_RoDlg(var P: TestPage "PAG OMs RoDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RoDlg(P) then E('set') else S('set', 'ok'); if not TClose_RoDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_RoDlg(var P: TestPage "PAG OMs RoDlg") begin R_RoDlg(P); if not TSet_RoDlg(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_RoDlg(var Pg: Page "PAG OMs RoDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RoDlg(var Pg: Page "PAG OMs RoDlg") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_RoDlg(var L: TestPage "PAG OMs Launch") begin L.ARoDlg.Invoke(); end;
    [TryFunction] local procedure TryAct_XFDlg(var L: TestPage "PAG OMs Launch") begin L.AXFDlg.Invoke(); end;
    [TryFunction] local procedure TPe_Nav(var P: TestPage "PAG OMs Nav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_Nav(var P: TestPage "PAG OMs Nav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_Nav(var P: TestPage "PAG OMs Nav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_Nav(var P: TestPage "PAG OMs Nav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_Nav(var P: TestPage "PAG OMs Nav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_Nav(var P: TestPage "PAG OMs Nav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_Nav(var P: TestPage "PAG OMs Nav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_Nav(var P: TestPage "PAG OMs Nav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_Nav(var P: TestPage "PAG OMs Nav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_Nav(var P: TestPage "PAG OMs Nav") begin P.OpenView(); end;
    local procedure R_Nav(var P: TestPage "PAG OMs Nav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_Nav(P) then E('pe'); if not TCap_Nav(P) then E('cap'); if not TNo_Nav(P) then E('no'); if not TNote_Nav(P) then E('note'); if not TNameE_Nav(P) then E('nameE');
    end;
    local procedure W_Nav(var P: TestPage "PAG OMs Nav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_Nav(P) then E('set') else S('set', 'ok'); if not TClose_Nav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_Nav(var P: TestPage "PAG OMs Nav") begin R_Nav(P); if not TSet_Nav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_Nav(var Pg: Page "PAG OMs Nav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_Nav(var Pg: Page "PAG OMs Nav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_Nav(var L: TestPage "PAG OMs Launch") begin L.ANav.Invoke(); end;
    [TryFunction] local procedure TPe_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin P.OpenView(); end;
    local procedure R_InsOffNav(var P: TestPage "PAG OMs InsOffNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_InsOffNav(P) then E('pe'); if not TCap_InsOffNav(P) then E('cap'); if not TNo_InsOffNav(P) then E('no'); if not TNote_InsOffNav(P) then E('note'); if not TNameE_InsOffNav(P) then E('nameE');
    end;
    local procedure W_InsOffNav(var P: TestPage "PAG OMs InsOffNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_InsOffNav(P) then E('set') else S('set', 'ok'); if not TClose_InsOffNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_InsOffNav(var P: TestPage "PAG OMs InsOffNav") begin R_InsOffNav(P); if not TSet_InsOffNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_InsOffNav(var Pg: Page "PAG OMs InsOffNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_InsOffNav(var Pg: Page "PAG OMs InsOffNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_InsOffNav(var L: TestPage "PAG OMs Launch") begin L.AInsOffNav.Invoke(); end;
    [TryFunction] local procedure TPe_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin P.OpenView(); end;
    local procedure R_ModOffNav(var P: TestPage "PAG OMs ModOffNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_ModOffNav(P) then E('pe'); if not TCap_ModOffNav(P) then E('cap'); if not TNo_ModOffNav(P) then E('no'); if not TNote_ModOffNav(P) then E('note'); if not TNameE_ModOffNav(P) then E('nameE');
    end;
    local procedure W_ModOffNav(var P: TestPage "PAG OMs ModOffNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_ModOffNav(P) then E('set') else S('set', 'ok'); if not TClose_ModOffNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_ModOffNav(var P: TestPage "PAG OMs ModOffNav") begin R_ModOffNav(P); if not TSet_ModOffNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_ModOffNav(var Pg: Page "PAG OMs ModOffNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_ModOffNav(var Pg: Page "PAG OMs ModOffNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_ModOffNav(var L: TestPage "PAG OMs Launch") begin L.AModOffNav.Invoke(); end;
    [TryFunction] local procedure TPe_RoNav(var P: TestPage "PAG OMs RoNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure TCap_RoNav(var P: TestPage "PAG OMs RoNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure TNo_RoNav(var P: TestPage "PAG OMs RoNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure TNote_RoNav(var P: TestPage "PAG OMs RoNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TNameE_RoNav(var P: TestPage "PAG OMs RoNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RoNav(var P: TestPage "PAG OMs RoNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RoNav(var P: TestPage "PAG OMs RoNav") begin P.Close(); end;
    [TryFunction] local procedure TOpenNew_RoNav(var P: TestPage "PAG OMs RoNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RoNav(var P: TestPage "PAG OMs RoNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RoNav(var P: TestPage "PAG OMs RoNav") begin P.OpenView(); end;
    local procedure R_RoNav(var P: TestPage "PAG OMs RoNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get());
        if not TPe_RoNav(P) then E('pe'); if not TCap_RoNav(P) then E('cap'); if not TNo_RoNav(P) then E('no'); if not TNote_RoNav(P) then E('note'); if not TNameE_RoNav(P) then E('nameE');
    end;
    local procedure W_RoNav(var P: TestPage "PAG OMs RoNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RoNav(P) then E('set') else S('set', 'ok'); if not TClose_RoNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('R3') then S('r3', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [ModalPageHandler] procedure HM_RoNav(var P: TestPage "PAG OMs RoNav") begin R_RoNav(P); if not TSet_RoNav(P) then E('set') else S('set', 'ok'); end;
    [TryFunction] local procedure TryRun_RoNav(var Pg: Page "PAG OMs RoNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RoNav(var Pg: Page "PAG OMs RoNav") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryAct_RoNav(var L: TestPage "PAG OMs Launch") begin L.ARoNav.Invoke(); end;
    [TryFunction] local procedure TryAct_XFNav(var L: TestPage "PAG OMs Launch") begin L.AXFNav.Invoke(); end;
}
codeunit 76407 "PAG OMs Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PAG OMs SubDlg", 'OnNewRecordEvent', '', false, false)]
    local procedure SubDlg(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") begin Error('sub boom'); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMs SubNav", 'OnNewRecordEvent', '', false, false)]
    local procedure SubNav(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") begin Error('sub boom'); end;
}
