// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert, table "PAG OMs Row" (PageOpenModesDialogStates.al)
// local object: the pages under test (their properties, triggers, extensions and subscribers are what each cell measures).
// Probe (al-runner issue 10776), second half of PageOpenModesDialogStates.al: a StandardDialog or NavigatePage over a source
// table by opening route (TestPage, Page.Run, RunModal, actions), by the kind of error OnNewRecord raises, with page variables,
// filters, OnFindRecord and repeater captions. A cell name is <group>_<route>_<page>. Measured equal on BC 27.5, 28.5 and 29.0 for most cells (CI confirms the rest).
// A test whose page fails in OnNewRecord declares its handlers, else BC answers "Unhandled UI" before the trigger runs; it
// then opens the page on a stored row, which runs the handlers. Measured values are from runs with the handlers declared.
// Not asserted: cells where BC ends the test with a FormAbortException, which no test can catch after the fact.

codeunit 76671 "PAG OMm Count"
{
    SingleInstance = true;
    var N: Integer; F: Integer;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind() begin F += 1; end;
    procedure GetFind(): Integer begin exit(F); end;
    procedure Reset() begin N := 0; F := 0; end;
}
page 76950 "PAG OMm DlgNone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76951 "PAG OMm DlgErrP"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgErrP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76952 "PAG OMm DlgErrE"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgErrE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76950 "PAG OMm DlgErrE X" extends "PAG OMm DlgErrE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Error('boom'); end; }
page 76953 "PAG OMm DlgErrS"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgErrS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76954 "PAG OMm DlgTfP"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgTfP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76955 "PAG OMm DlgTfE"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgTfE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76951 "PAG OMm DlgTfE X" extends "PAG OMm DlgTfE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Rec.TestField(Name); end; }
page 76956 "PAG OMm DlgTfS"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgTfS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76957 "PAG OMm DlgGetP"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgGetP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Other.Get('NOPE'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76958 "PAG OMm DlgGetE"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgGetE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76952 "PAG OMm DlgGetE X" extends "PAG OMm DlgGetE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Other.Get('NOPE'); end; }
page 76959 "PAG OMm DlgGetS"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgGetS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76960 "PAG OMm DlgDivP"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgDivP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Zero := 0; Zero := 1 div Zero; end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76961 "PAG OMm DlgDivE"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgDivE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76953 "PAG OMm DlgDivE X" extends "PAG OMm DlgDivE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Zero := 0; Zero := 1 div Zero; end; }
page 76962 "PAG OMm DlgDivS"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DlgDivS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76963 "PAG OMm NavNone"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76964 "PAG OMm NavErrP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavErrP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76965 "PAG OMm NavErrE"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavErrE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76954 "PAG OMm NavErrE X" extends "PAG OMm NavErrE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Error('boom'); end; }
page 76966 "PAG OMm NavErrS"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavErrS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76967 "PAG OMm NavTfP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavTfP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76968 "PAG OMm NavTfE"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavTfE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76955 "PAG OMm NavTfE X" extends "PAG OMm NavTfE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Rec.TestField(Name); end; }
page 76969 "PAG OMm NavTfS"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavTfS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76970 "PAG OMm NavGetP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavGetP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Other.Get('NOPE'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76971 "PAG OMm NavGetE"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavGetE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76956 "PAG OMm NavGetE X" extends "PAG OMm NavGetE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Other.Get('NOPE'); end; }
page 76972 "PAG OMm NavGetS"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavGetS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76973 "PAG OMm NavDivP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavDivP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Zero := 0; Zero := 1 div Zero; end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76974 "PAG OMm NavDivE"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavDivE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
pageextension 76957 "PAG OMm NavDivE X" extends "PAG OMm NavDivE" { trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Zero := 0; Zero := 1 div Zero; end; }
page 76975 "PAG OMm NavDivS"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap NavDivS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76976 "PAG OMm NoCapNone"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76977 "PAG OMm NoCapTfP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Rec.TestField(Name); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76978 "PAG OMm VarDlgNone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap VarDlgNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; trigger OnValidate() begin OtherVar := 'V:' + Note; end; } field(OtherF; OtherVar) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Note := 'OPEN'; OtherVar := 'OTH'; end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76979 "PAG OMm VarDlgErrP"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap VarDlgErrP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; trigger OnValidate() begin OtherVar := 'V:' + Note; end; } field(OtherF; OtherVar) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Note := 'OPEN'; OtherVar := 'OTH'; end;
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76980 "PAG OMm VarNavNone"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap VarNavNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; trigger OnValidate() begin OtherVar := 'V:' + Note; end; } field(OtherF; OtherVar) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Note := 'OPEN'; OtherVar := 'OTH'; end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76981 "PAG OMm VarNavErrP"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap VarNavErrP';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; trigger OnValidate() begin OtherVar := 'V:' + Note; end; } field(OtherF; OtherVar) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Note := 'OPEN'; OtherVar := 'OTH'; end;
    
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "PAG OMs Row"; Zero: Integer; begin Cnt.Add(); Note := 'NEW'; Error('boom'); end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76982 "PAG OMm StvDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap StvDlg';
    SourceTableView = where(Name = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76983 "PAG OMm StvNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap StvNav';
    SourceTableView = where(Name = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76984 "PAG OMm FltDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap FltDlg';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    trigger OnOpenPage() begin Rec.SetRange(Name, 'ZZZ'); end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76985 "PAG OMm FltNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap FltNav';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    trigger OnOpenPage() begin Rec.SetRange(Name, 'ZZZ'); end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76986 "PAG OMm PkDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap PkDlg';
    SourceTableView = where("No." = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76987 "PAG OMm PkNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap PkNav';
    SourceTableView = where("No." = const('ZZZ'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76988 "PAG OMm RngDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap RngDlg';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    trigger OnOpenPage() begin Rec.SetRange(Name, 'A', 'B'); end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76989 "PAG OMm RngNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap RngNav';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    trigger OnOpenPage() begin Rec.SetRange(Name, 'A', 'B'); end;
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76990 "PAG OMm FindDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap FindDlg';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    trigger OnFindRecord(Which: Text): Boolean begin Cnt.AddFind(); exit(Rec.Find(Which)); end;
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76991 "PAG OMm FindNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap FindNav';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    trigger OnFindRecord(Which: Text): Boolean begin Cnt.AddFind(); exit(Rec.Find(Which)); end;
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76992 "PAG OMm DcfDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DcfDlg';
    DataCaptionFields = Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76993 "PAG OMm DcfNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DcfNav';
    DataCaptionFields = Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76994 "PAG OMm DceDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DceDlg';
    DataCaptionExpression = 'Expr ' + Rec.Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76995 "PAG OMm DceNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    Caption = 'Cap DceNav';
    DataCaptionExpression = 'Expr ' + Rec.Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76996 "PAG OMm DcfNoCap"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    DataCaptionFields = Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76997 "PAG OMm DceNoCap"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMs Row";
    
    DataCaptionExpression = 'Expr ' + Rec.Name;
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All;  }  } } }
    
    
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Note := 'NEW';  end;
    var Note: Text[30]; OtherVar: Text[40]; Cnt: Codeunit "PAG OMm Count";
}
page 76998 "PAG OMm Launch"
{
    PageType = Card; ApplicationArea = All;
    layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } }
    actions { area(Processing) { action(AN_DlgNone) { ApplicationArea = All; RunObject = page "PAG OMm DlgNone";  } action(AL_DlgNone) { ApplicationArea = All; RunObject = page "PAG OMm DlgNone"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgNone) { ApplicationArea = All; RunObject = page "PAG OMm DlgNone"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgNone) { ApplicationArea = All; RunObject = page "PAG OMm DlgNone"; RunPageMode = Create; } action(AN_DlgErrP) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrP";  } action(AL_DlgErrP) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrP"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgErrP) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrP"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgErrP) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrP"; RunPageMode = Create; } action(AN_DlgErrE) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrE";  } action(AL_DlgErrE) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrE"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgErrE) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrE"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgErrE) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrE"; RunPageMode = Create; } action(AN_DlgErrS) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrS";  } action(AL_DlgErrS) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrS"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgErrS) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrS"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgErrS) { ApplicationArea = All; RunObject = page "PAG OMm DlgErrS"; RunPageMode = Create; } action(AN_DlgTfP) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfP";  } action(AL_DlgTfP) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfP"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgTfP) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfP"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgTfP) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfP"; RunPageMode = Create; } action(AN_DlgTfE) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfE";  } action(AL_DlgTfE) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfE"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgTfE) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfE"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgTfE) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfE"; RunPageMode = Create; } action(AN_DlgTfS) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfS";  } action(AL_DlgTfS) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfS"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgTfS) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfS"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgTfS) { ApplicationArea = All; RunObject = page "PAG OMm DlgTfS"; RunPageMode = Create; } action(AN_DlgGetP) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetP";  } action(AL_DlgGetP) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetP"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgGetP) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetP"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgGetP) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetP"; RunPageMode = Create; } action(AN_DlgGetE) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetE";  } action(AL_DlgGetE) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetE"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgGetE) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetE"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgGetE) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetE"; RunPageMode = Create; } action(AN_DlgGetS) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetS";  } action(AL_DlgGetS) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetS"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgGetS) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetS"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgGetS) { ApplicationArea = All; RunObject = page "PAG OMm DlgGetS"; RunPageMode = Create; } action(AN_DlgDivP) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivP";  } action(AL_DlgDivP) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivP"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgDivP) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivP"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgDivP) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivP"; RunPageMode = Create; } action(AN_DlgDivE) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivE";  } action(AL_DlgDivE) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivE"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgDivE) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivE"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgDivE) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivE"; RunPageMode = Create; } action(AN_DlgDivS) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivS";  } action(AL_DlgDivS) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivS"; RunPageLink = "No." = const('ZZZ'); } action(AV_DlgDivS) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivS"; RunPageView = where(Name = const('ZZZ')); } action(AC_DlgDivS) { ApplicationArea = All; RunObject = page "PAG OMm DlgDivS"; RunPageMode = Create; } action(AN_NavNone) { ApplicationArea = All; RunObject = page "PAG OMm NavNone";  } action(AL_NavNone) { ApplicationArea = All; RunObject = page "PAG OMm NavNone"; RunPageLink = "No." = const('ZZZ'); } action(AV_NavNone) { ApplicationArea = All; RunObject = page "PAG OMm NavNone"; RunPageView = where(Name = const('ZZZ')); } action(AC_NavNone) { ApplicationArea = All; RunObject = page "PAG OMm NavNone"; RunPageMode = Create; } action(AN_NavErrP) { ApplicationArea = All; RunObject = page "PAG OMm NavErrP";  } action(AL_NavErrP) { ApplicationArea = All; RunObject = page "PAG OMm NavErrP"; RunPageLink = "No." = const('ZZZ'); } action(AV_NavErrP) { ApplicationArea = All; RunObject = page "PAG OMm NavErrP"; RunPageView = where(Name = const('ZZZ')); } action(AC_NavErrP) { ApplicationArea = All; RunObject = page "PAG OMm NavErrP"; RunPageMode = Create; } action(AN_NavTfP) { ApplicationArea = All; RunObject = page "PAG OMm NavTfP";  } action(AL_NavTfP) { ApplicationArea = All; RunObject = page "PAG OMm NavTfP"; RunPageLink = "No." = const('ZZZ'); } action(AV_NavTfP) { ApplicationArea = All; RunObject = page "PAG OMm NavTfP"; RunPageView = where(Name = const('ZZZ')); } action(AC_NavTfP) { ApplicationArea = All; RunObject = page "PAG OMm NavTfP"; RunPageMode = Create; } action(AN_NavGetP) { ApplicationArea = All; RunObject = page "PAG OMm NavGetP";  } action(AL_NavGetP) { ApplicationArea = All; RunObject = page "PAG OMm NavGetP"; RunPageLink = "No." = const('ZZZ'); } action(AV_NavGetP) { ApplicationArea = All; RunObject = page "PAG OMm NavGetP"; RunPageView = where(Name = const('ZZZ')); } action(AC_NavGetP) { ApplicationArea = All; RunObject = page "PAG OMm NavGetP"; RunPageMode = Create; } action(AN_NavDivP) { ApplicationArea = All; RunObject = page "PAG OMm NavDivP";  } action(AL_NavDivP) { ApplicationArea = All; RunObject = page "PAG OMm NavDivP"; RunPageLink = "No." = const('ZZZ'); } action(AV_NavDivP) { ApplicationArea = All; RunObject = page "PAG OMm NavDivP"; RunPageView = where(Name = const('ZZZ')); } action(AC_NavDivP) { ApplicationArea = All; RunObject = page "PAG OMm NavDivP"; RunPageMode = Create; } action(AN_NoCapNone) { ApplicationArea = All; RunObject = page "PAG OMm NoCapNone";  } action(AN_NoCapTfP) { ApplicationArea = All; RunObject = page "PAG OMm NoCapTfP";  } action(AN_VarDlgNone) { ApplicationArea = All; RunObject = page "PAG OMm VarDlgNone";  } action(AN_VarDlgErrP) { ApplicationArea = All; RunObject = page "PAG OMm VarDlgErrP";  } action(AN_FindDlg) { ApplicationArea = All; RunObject = page "PAG OMm FindDlg";  } action(AL_FindDlg) { ApplicationArea = All; RunObject = page "PAG OMm FindDlg"; RunPageLink = "No." = const('ZZZ'); } action(AV_FindDlg) { ApplicationArea = All; RunObject = page "PAG OMm FindDlg"; RunPageView = where(Name = const('ZZZ')); } action(AC_FindDlg) { ApplicationArea = All; RunObject = page "PAG OMm FindDlg"; RunPageMode = Create; } action(AN_FindNav) { ApplicationArea = All; RunObject = page "PAG OMm FindNav";  } action(AL_FindNav) { ApplicationArea = All; RunObject = page "PAG OMm FindNav"; RunPageLink = "No." = const('ZZZ'); } action(AV_FindNav) { ApplicationArea = All; RunObject = page "PAG OMm FindNav"; RunPageView = where(Name = const('ZZZ')); } action(AC_FindNav) { ApplicationArea = All; RunObject = page "PAG OMm FindNav"; RunPageMode = Create; } action(AC_NavErrE) { ApplicationArea = All; RunObject = page "PAG OMm NavErrE"; RunPageMode = Create; } action(AC_NavErrS) { ApplicationArea = All; RunObject = page "PAG OMm NavErrS"; RunPageMode = Create; } action(AC_NavTfE) { ApplicationArea = All; RunObject = page "PAG OMm NavTfE"; RunPageMode = Create; } action(AC_NavTfS) { ApplicationArea = All; RunObject = page "PAG OMm NavTfS"; RunPageMode = Create; } action(AC_NavGetE) { ApplicationArea = All; RunObject = page "PAG OMm NavGetE"; RunPageMode = Create; } action(AC_NavGetS) { ApplicationArea = All; RunObject = page "PAG OMm NavGetS"; RunPageMode = Create; } action(AC_NavDivE) { ApplicationArea = All; RunObject = page "PAG OMm NavDivE"; RunPageMode = Create; } action(AC_NavDivS) { ApplicationArea = All; RunObject = page "PAG OMm NavDivS"; RunPageMode = Create; } } }
    var X: Integer;
}
codeunit 76670 "PAG OMm Matrix"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Saw: Text; Cnt: Codeunit "PAG OMm Count";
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
    local procedure S(What: Text; Value: Variant) begin Saw += What + '=' + Format(Value) + ';'; end;
    local procedure E(What: Text) begin Saw += What + '=ERR[' + GetLastErrorText() + '];'; end;
    [Test]
    [HandlerFunctions('HP_DlgNone')]
    procedure Try_PH_DlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgNone";
    begin
        Clean(); if not TryRun_DlgNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Try_AN_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Try_AL_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Try_AV_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Try_AC_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HP_DlgErrP')]
    procedure Try_PH_DlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgErrP";
    begin
        Clean(); if not TryRun_DlgErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Try_AN_DlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Try_AL_DlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Try_AV_DlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Try_AC_DlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HP_DlgErrE')]
    procedure Try_PH_DlgErrE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgErrE";
    begin
        Clean(); if not TryRun_DlgErrE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap DlgErrE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgErrE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrE')]
    procedure Try_AN_DlgErrE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgErrE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgErrE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrE')]
    procedure Try_AL_DlgErrE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgErrE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgErrE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrE')]
    procedure Try_AV_DlgErrE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgErrE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgErrE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrE')]
    procedure Try_AC_DlgErrE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgErrE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrE;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_DlgErrE');
    end;
    [Test]
    [HandlerFunctions('HP_DlgErrS')]
    procedure Try_PH_DlgErrS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgErrS";
    begin
        Clean(); if not TryRun_DlgErrS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap DlgErrS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgErrS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrS')]
    procedure Try_AN_DlgErrS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgErrS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgErrS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrS')]
    procedure Try_AL_DlgErrS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgErrS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgErrS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrS')]
    procedure Try_AV_DlgErrS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgErrS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgErrS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrS')]
    procedure Try_AC_DlgErrS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgErrS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrS;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_DlgErrS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfP')]
    procedure Try_MH_DlgTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfP";
    begin
        Clean(); if not TryModal_DlgTfP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_DlgTfP');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    procedure Try_AC_DlgTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgTfP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_DlgTfP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfE')]
    procedure Try_MH_DlgTfE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfE";
    begin
        Clean(); if not TryModal_DlgTfE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_DlgTfE');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfE");
    end;
    [Test]
    procedure Try_AC_DlgTfE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgTfE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_DlgTfE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfS')]
    procedure Try_MH_DlgTfS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfS";
    begin
        Clean(); if not TryModal_DlgTfS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_DlgTfS');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfS");
    end;
    [Test]
    procedure Try_AC_DlgTfS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgTfS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_DlgTfS');
    end;
    [Test]
    procedure Try_ON_DlgGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetP";
    begin
        Clean(); if not TOpenNew_DlgGetP(P) then E('open') else begin R_DlgGetP(P); W_DlgGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_DlgGetP');
    end;
    [Test]
    procedure Try_OE_DlgGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetP";
    begin
        Clean(); if not TOpenEdit_DlgGetP(P) then E('open') else begin R_DlgGetP(P); W_DlgGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OE_DlgGetP');
    end;
    [Test]
    procedure Try_OV_DlgGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetP";
    begin
        Clean(); if not TOpenView_DlgGetP(P) then E('open') else begin R_DlgGetP(P); W_DlgGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OV_DlgGetP');
    end;
    [Test]
    procedure Try_TR_DlgGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetP"; P: TestPage "PAG OMm DlgGetP";
    begin
        Clean(); P.Trap(); if not TryRun_DlgGetP(Pg) then E('open') else begin R_DlgGetP(P); W_DlgGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_TR_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Try_MH_DlgGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetP";
    begin
        Clean(); if not TryModal_DlgGetP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HP_DlgGetP')]
    procedure Try_PH_DlgGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetP";
    begin
        Clean(); if not TryRun_DlgGetP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Try_AN_DlgGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Try_AL_DlgGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Try_AV_DlgGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Try_AC_DlgGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_DlgGetP');
    end;
    [Test]
    procedure Try_ON_DlgGetE()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetE";
    begin
        Clean(); if not TOpenNew_DlgGetE(P) then E('open') else begin R_DlgGetE(P); W_DlgGetE(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_DlgGetE');
    end;
    [Test]
    procedure Try_OE_DlgGetE()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetE";
    begin
        Clean(); if not TOpenEdit_DlgGetE(P) then E('open') else begin R_DlgGetE(P); W_DlgGetE(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OE_DlgGetE');
    end;
    [Test]
    procedure Try_OV_DlgGetE()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetE";
    begin
        Clean(); if not TOpenView_DlgGetE(P) then E('open') else begin R_DlgGetE(P); W_DlgGetE(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OV_DlgGetE');
    end;
    [Test]
    procedure Try_TR_DlgGetE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetE"; P: TestPage "PAG OMm DlgGetE";
    begin
        Clean(); P.Trap(); if not TryRun_DlgGetE(Pg) then E('open') else begin R_DlgGetE(P); W_DlgGetE(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_TR_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetE')]
    procedure Try_MH_DlgGetE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetE";
    begin
        Clean(); if not TryModal_DlgGetE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HP_DlgGetE')]
    procedure Try_PH_DlgGetE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetE";
    begin
        Clean(); if not TryRun_DlgGetE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetE')]
    procedure Try_AN_DlgGetE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgGetE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetE')]
    procedure Try_AL_DlgGetE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgGetE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetE')]
    procedure Try_AV_DlgGetE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgGetE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgGetE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetE')]
    procedure Try_AC_DlgGetE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgGetE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap DlgGetE;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_DlgGetE');
    end;
    [Test]
    procedure Try_ON_DlgGetS()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetS";
    begin
        Clean(); if not TOpenNew_DlgGetS(P) then E('open') else begin R_DlgGetS(P); W_DlgGetS(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_DlgGetS');
    end;
    [Test]
    procedure Try_OE_DlgGetS()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetS";
    begin
        Clean(); if not TOpenEdit_DlgGetS(P) then E('open') else begin R_DlgGetS(P); W_DlgGetS(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OE_DlgGetS');
    end;
    [Test]
    procedure Try_OV_DlgGetS()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetS";
    begin
        Clean(); if not TOpenView_DlgGetS(P) then E('open') else begin R_DlgGetS(P); W_DlgGetS(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OV_DlgGetS');
    end;
    [Test]
    procedure Try_TR_DlgGetS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetS"; P: TestPage "PAG OMm DlgGetS";
    begin
        Clean(); P.Trap(); if not TryRun_DlgGetS(Pg) then E('open') else begin R_DlgGetS(P); W_DlgGetS(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_TR_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetS')]
    procedure Try_MH_DlgGetS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetS";
    begin
        Clean(); if not TryModal_DlgGetS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HP_DlgGetS')]
    procedure Try_PH_DlgGetS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetS";
    begin
        Clean(); if not TryRun_DlgGetS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetS')]
    procedure Try_AN_DlgGetS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_DlgGetS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetS')]
    procedure Try_AL_DlgGetS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_DlgGetS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetS')]
    procedure Try_AV_DlgGetS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_DlgGetS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetS')]
    procedure Try_AC_DlgGetS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgGetS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap DlgGetS;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_DlgGetS');
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivP')]
    procedure Try_MH_DlgDivP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivP";
    begin
        Clean(); if not TryModal_DlgDivP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_DlgDivP');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    procedure Try_AC_DlgDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgDivP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_DlgDivP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivE')]
    procedure Try_MH_DlgDivE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivE";
    begin
        Clean(); if not TryModal_DlgDivE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_DlgDivE');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivE");
    end;
    [Test]
    procedure Try_AC_DlgDivE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgDivE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_DlgDivE');
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivS')]
    procedure Try_MH_DlgDivS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivS";
    begin
        Clean(); if not TryModal_DlgDivS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_DlgDivS');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivS");
    end;
    [Test]
    procedure Try_AC_DlgDivS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_DlgDivS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_DlgDivS');
    end;
    [Test]
    [HandlerFunctions('HP_NavNone')]
    procedure Try_PH_NavNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavNone";
    begin
        Clean(); if not TryRun_NavNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap NavNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_NavNone');
    end;
    [Test]
    [HandlerFunctions('HM_NavNone')]
    procedure Try_AN_NavNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_NavNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap NavNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_NavNone');
    end;
    [Test]
    [HandlerFunctions('HM_NavNone')]
    procedure Try_AL_NavNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_NavNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap NavNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_NavNone');
    end;
    [Test]
    [HandlerFunctions('HM_NavNone')]
    procedure Try_AV_NavNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_NavNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap NavNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_NavNone');
    end;
    [Test]
    [HandlerFunctions('HM_NavNone')]
    procedure Try_AC_NavNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap NavNone;no=;name=;note=NEW;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_NavNone');
    end;
    [Test]
    [HandlerFunctions('HP_NavErrP')]
    procedure Try_PH_NavErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavErrP";
    begin
        Clean(); if not TryRun_NavErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap NavErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_NavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrP')]
    procedure Try_AN_NavErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_NavErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_NavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrP')]
    procedure Try_AL_NavErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_NavErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_NavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrP')]
    procedure Try_AV_NavErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_NavErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_NavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrP')]
    procedure Try_AC_NavErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrP;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_NavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_NavTfP')]
    procedure Try_MH_NavTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavTfP";
    begin
        Clean(); if not TryModal_NavTfP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_NavTfP');
        Init(); Page.RunModal(Page::"PAG OMm NavTfP");
    end;
    [Test]
    procedure Try_AC_NavTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavTfP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_NavTfP');
    end;
    [Test]
    [HandlerFunctions('HM_NavTfE')]
    procedure Try_MH_NavTfE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavTfE";
    begin
        Clean(); if not TryModal_NavTfE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_NavTfE');
        Init(); Page.RunModal(Page::"PAG OMm NavTfE");
    end;
    [Test]
    [HandlerFunctions('HM_NavTfS')]
    procedure Try_MH_NavTfS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavTfS";
    begin
        Clean(); if not TryModal_NavTfS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_NavTfS');
        Init(); Page.RunModal(Page::"PAG OMm NavTfS");
    end;
    [Test]
    procedure Try_ON_NavGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NavGetP";
    begin
        Clean(); if not TOpenNew_NavGetP(P) then E('open') else begin R_NavGetP(P); W_NavGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_NavGetP');
    end;
    [Test]
    procedure Try_OE_NavGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NavGetP";
    begin
        Clean(); if not TOpenEdit_NavGetP(P) then E('open') else begin R_NavGetP(P); W_NavGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OE_NavGetP');
    end;
    [Test]
    procedure Try_OV_NavGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NavGetP";
    begin
        Clean(); if not TOpenView_NavGetP(P) then E('open') else begin R_NavGetP(P); W_NavGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OV_NavGetP');
    end;
    [Test]
    procedure Try_TR_NavGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavGetP"; P: TestPage "PAG OMm NavGetP";
    begin
        Clean(); P.Trap(); if not TryRun_NavGetP(Pg) then E('open') else begin R_NavGetP(P); W_NavGetP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_TR_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetP')]
    procedure Try_MH_NavGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavGetP";
    begin
        Clean(); if not TryModal_NavGetP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HP_NavGetP')]
    procedure Try_PH_NavGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavGetP";
    begin
        Clean(); if not TryRun_NavGetP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetP')]
    procedure Try_AN_NavGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_NavGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetP')]
    procedure Try_AL_NavGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_NavGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AL_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetP')]
    procedure Try_AV_NavGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_NavGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AV_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetP')]
    procedure Try_AC_NavGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavGetP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap NavGetP;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_NavGetP');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetE')]
    procedure Try_MH_NavGetE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavGetE";
    begin
        Clean(); if not TryModal_NavGetE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_NavGetE');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetS')]
    procedure Try_MH_NavGetS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavGetS";
    begin
        Clean(); if not TryModal_NavGetS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_NavGetS');
    end;
    [Test]
    [HandlerFunctions('HM_NavDivP')]
    procedure Try_MH_NavDivP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavDivP";
    begin
        Clean(); if not TryModal_NavDivP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_NavDivP');
        Init(); Page.RunModal(Page::"PAG OMm NavDivP");
    end;
    [Test]
    procedure Try_AC_NavDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavDivP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_NavDivP');
    end;
    [Test]
    [HandlerFunctions('HM_NavDivE')]
    procedure Try_MH_NavDivE()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavDivE";
    begin
        Clean(); if not TryModal_NavDivE(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_NavDivE');
        Init(); Page.RunModal(Page::"PAG OMm NavDivE");
    end;
    [Test]
    [HandlerFunctions('HM_NavDivS')]
    procedure Try_MH_NavDivS()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NavDivS";
    begin
        Clean(); if not TryModal_NavDivS(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_MH_NavDivS');
        Init(); Page.RunModal(Page::"PAG OMm NavDivS");
    end;
    [Test]
    procedure Try_ON_NoCapNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NoCapNone";
    begin
        Clean(); if not TOpenNew_NoCapNone(P) then E('open') else begin R_NoCapNone(P); W_NoCapNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMm NoCapNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_NoCapNone');
    end;
    [Test]
    procedure Try_OE_NoCapNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NoCapNone";
    begin
        Clean(); if not TOpenEdit_NoCapNone(P) then E('open') else begin R_NoCapNone(P); W_NoCapNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=PAG OMm NoCapNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_OE_NoCapNone');
    end;
    [Test]
    [HandlerFunctions('HM_NoCapNone')]
    procedure Try_MH_NoCapNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NoCapNone";
    begin
        Clean(); if not TryModal_NoCapNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=PAG OMm NoCapNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_MH_NoCapNone');
    end;
    [Test]
    [HandlerFunctions('HP_NoCapNone')]
    procedure Try_PH_NoCapNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NoCapNone";
    begin
        Clean(); if not TryRun_NoCapNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=PAG OMm NoCapNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_PH_NoCapNone');
    end;
    [Test]
    [HandlerFunctions('HM_NoCapNone')]
    procedure Try_AN_NoCapNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_NoCapNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=PAG OMm NoCapNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_AN_NoCapNone');
    end;
    [Test]
    [HandlerFunctions('HM_NoCapTfP')]
    procedure Try_MH_NoCapTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm NoCapTfP";
    begin
        Clean(); if not TryModal_NoCapTfP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_MH_NoCapTfP');
        Init(); Page.RunModal(Page::"PAG OMm NoCapTfP");
    end;
    [Test]
    procedure Ae_ON_DlgTfP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgTfP";
    begin
        Clean(); asserterror P.OpenNew(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_ON_DlgTfP');
    end;
    [Test]
    procedure Ae_OE_DlgTfP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgTfP";
    begin
        Clean(); asserterror P.OpenEdit(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_OE_DlgTfP');
    end;
    [Test]
    procedure Ae_OV_DlgTfP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgTfP";
    begin
        Clean(); asserterror P.OpenView(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_OV_DlgTfP');
    end;
    [Test]
    procedure Ae_TR_DlgTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfP"; P: TestPage "PAG OMm DlgTfP";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_TR_DlgTfP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfP')]
    procedure Ae_MH_DlgTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfP";
    begin
        Clean(); asserterror Pg.RunModal(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_MH_DlgTfP');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    [HandlerFunctions('HP_DlgTfP')]
    procedure Ae_PH_DlgTfP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgTfP";
    begin
        Clean(); asserterror Pg.Run(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_PH_DlgTfP');
        Init(); Page.Run(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfP,HP_DlgTfP')]
    procedure Ae_AN_DlgTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AN_DlgTfP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_AN_DlgTfP');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfP"); Page.Run(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfP,HP_DlgTfP')]
    procedure Ae_AL_DlgTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AL_DlgTfP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=ZZZ. It cannot be zero or empty.;n=1;', Saw, 'Ae_AL_DlgTfP');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfP"); Page.Run(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgTfP,HP_DlgTfP')]
    procedure Ae_AV_DlgTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AV_DlgTfP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_AV_DlgTfP');
        Init(); Page.RunModal(Page::"PAG OMm DlgTfP"); Page.Run(Page::"PAG OMm DlgTfP");
    end;
    [Test]
    procedure Ae_AC_DlgTfP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AC_DlgTfP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.;n=1;', Saw, 'Ae_AC_DlgTfP');
    end;
    [Test]
    procedure Bare_ON_DlgErrP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgErrP";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_DlgErrP(P); W_DlgErrP(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Bare_ON_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Bare_MH_DlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgErrP";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_MH_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HP_DlgErrP')]
    procedure Bare_PH_DlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgErrP";
    begin
        Clean(); Pg.Run(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_PH_DlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgErrP')]
    procedure Bare_AN_DlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); L.AN_DlgErrP.Invoke(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap DlgErrP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_AN_DlgErrP');
    end;
    [Test]
    procedure Bare_ON_DlgGetP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgGetP";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_DlgGetP(P); W_DlgGetP(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Bare_ON_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Bare_MH_DlgGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetP";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_MH_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HP_DlgGetP')]
    procedure Bare_PH_DlgGetP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgGetP";
    begin
        Clean(); Pg.Run(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_PH_DlgGetP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgGetP')]
    procedure Bare_AN_DlgGetP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); L.AN_DlgGetP.Invoke(); S('ret', 'ok'); S('rows', Row.Count());
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap DlgGetP;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];ret=ok;rows=0;n=1;', Saw, 'Bare_AN_DlgGetP');
    end;
    [Test]
    procedure Var_ON_VarDlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgNone";
    begin
        Clean(); if not TOpenNew_VarDlgNone(P) then E('open') else begin R_VarDlgNone(P); W_VarDlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_ON_VarDlgNone');
    end;
    [Test]
    procedure Var_OE_VarDlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgNone";
    begin
        Clean(); if not TOpenEdit_VarDlgNone(P) then E('open') else begin R_VarDlgNone(P); W_VarDlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_OE_VarDlgNone');
    end;
    [Test]
    procedure Var_OV_VarDlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgNone";
    begin
        Clean(); if not TOpenView_VarDlgNone(P) then E('open') else begin R_VarDlgNone(P); W_VarDlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_OV_VarDlgNone');
    end;
    [Test]
    procedure Var_TR_VarDlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgNone"; P: TestPage "PAG OMm VarDlgNone";
    begin
        Clean(); P.Trap(); if not TryRun_VarDlgNone(Pg) then E('open') else begin R_VarDlgNone(P); W_VarDlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_TR_VarDlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_VarDlgNone')]
    procedure Var_MH_VarDlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgNone";
    begin
        Clean(); if not TryModal_VarDlgNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_MH_VarDlgNone');
    end;
    [Test]
    [HandlerFunctions('HP_VarDlgNone')]
    procedure Var_PH_VarDlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgNone";
    begin
        Clean(); if not TryRun_VarDlgNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_PH_VarDlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_VarDlgNone')]
    procedure Var_AN_VarDlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_VarDlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap VarDlgNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_AN_VarDlgNone');
    end;
    [Test]
    procedure Var_ON_VarDlgErrP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgErrP";
    begin
        Clean(); if not TOpenNew_VarDlgErrP(P) then E('open') else begin R_VarDlgErrP(P); W_VarDlgErrP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_ON_VarDlgErrP');
    end;
    [Test]
    procedure Var_OE_VarDlgErrP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgErrP";
    begin
        Clean(); if not TOpenEdit_VarDlgErrP(P) then E('open') else begin R_VarDlgErrP(P); W_VarDlgErrP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_OE_VarDlgErrP');
    end;
    [Test]
    procedure Var_OV_VarDlgErrP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarDlgErrP";
    begin
        Clean(); if not TOpenView_VarDlgErrP(P) then E('open') else begin R_VarDlgErrP(P); W_VarDlgErrP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_OV_VarDlgErrP');
    end;
    [Test]
    procedure Var_TR_VarDlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgErrP"; P: TestPage "PAG OMm VarDlgErrP";
    begin
        Clean(); P.Trap(); if not TryRun_VarDlgErrP(Pg) then E('open') else begin R_VarDlgErrP(P); W_VarDlgErrP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_TR_VarDlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_VarDlgErrP')]
    procedure Var_MH_VarDlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgErrP";
    begin
        Clean(); if not TryModal_VarDlgErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_MH_VarDlgErrP');
    end;
    [Test]
    [HandlerFunctions('HP_VarDlgErrP')]
    procedure Var_PH_VarDlgErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarDlgErrP";
    begin
        Clean(); if not TryRun_VarDlgErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_PH_VarDlgErrP');
    end;
    [Test]
    [HandlerFunctions('HM_VarDlgErrP')]
    procedure Var_AN_VarDlgErrP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_VarDlgErrP(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap VarDlgErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_AN_VarDlgErrP');
    end;
    [Test]
    procedure Var_ON_VarNavNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarNavNone";
    begin
        Clean(); if not TOpenNew_VarNavNone(P) then E('open') else begin R_VarNavNone(P); W_VarNavNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap VarNavNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_ON_VarNavNone');
    end;
    [Test]
    [HandlerFunctions('HM_VarNavNone')]
    procedure Var_MH_VarNavNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarNavNone";
    begin
        Clean(); if not TryModal_VarNavNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap VarNavNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_MH_VarNavNone');
    end;
    [Test]
    [HandlerFunctions('HP_VarNavNone')]
    procedure Var_PH_VarNavNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarNavNone";
    begin
        Clean(); if not TryRun_VarNavNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap VarNavNone;no=;name=;note=NEW;nameE=No;oth=OTH;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_PH_VarNavNone');
    end;
    [Test]
    procedure Var_ON_VarNavErrP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm VarNavErrP";
    begin
        Clean(); if not TOpenNew_VarNavErrP(P) then E('open') else begin R_VarNavErrP(P); W_VarNavErrP(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=boom;n0=1;pe=Yes;cap=Cap VarNavErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_ON_VarNavErrP');
    end;
    [Test]
    [HandlerFunctions('HM_VarNavErrP')]
    procedure Var_MH_VarNavErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarNavErrP";
    begin
        Clean(); if not TryModal_VarNavErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap VarNavErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_MH_VarNavErrP');
    end;
    [Test]
    [HandlerFunctions('HP_VarNavErrP')]
    procedure Var_PH_VarNavErrP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm VarNavErrP";
    begin
        Clean(); if not TryRun_VarNavErrP(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=boom;n0=1;pe=Yes;cap=Cap VarNavErrP;no=;name=;note=;nameE=No;oth=;setnote=ok;note=x;oth=V:x;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Var_PH_VarNavErrP');
    end;
    [Test]
    procedure Fil_ON_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm StvDlg";
    begin
        Clean(); if not TOpenNew_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_StvDlg');
    end;
    [Test]
    procedure Fil_OE_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm StvDlg";
    begin
        Clean(); if not TOpenEdit_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OE_StvDlg');
    end;
    [Test]
    procedure Fil_OV_StvDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm StvDlg";
    begin
        Clean(); if not TOpenView_StvDlg(P) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OV_StvDlg');
    end;
    [Test]
    procedure Fil_TR_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm StvDlg"; P: TestPage "PAG OMm StvDlg";
    begin
        Clean(); P.Trap(); if not TryRun_StvDlg(Pg) then E('open') else begin R_StvDlg(P); W_StvDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_TR_StvDlg');
    end;
    [Test]
    [HandlerFunctions('HM_StvDlg')]
    procedure Fil_MH_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm StvDlg";
    begin
        Clean(); if not TryModal_StvDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_StvDlg');
    end;
    [Test]
    [HandlerFunctions('HP_StvDlg')]
    procedure Fil_PH_StvDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm StvDlg";
    begin
        Clean(); if not TryRun_StvDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap StvDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_PH_StvDlg');
    end;
    [Test]
    procedure Fil_ON_StvNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm StvNav";
    begin
        Clean(); if not TOpenNew_StvNav(P) then E('open') else begin R_StvNav(P); W_StvNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap StvNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_StvNav');
    end;
    [Test]
    [HandlerFunctions('HM_StvNav')]
    procedure Fil_MH_StvNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm StvNav";
    begin
        Clean(); if not TryModal_StvNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap StvNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_StvNav');
    end;
    [Test]
    procedure Fil_ON_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FltDlg";
    begin
        Clean(); if not TOpenNew_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_FltDlg');
    end;
    [Test]
    procedure Fil_OE_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FltDlg";
    begin
        Clean(); if not TOpenEdit_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OE_FltDlg');
    end;
    [Test]
    procedure Fil_OV_FltDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FltDlg";
    begin
        Clean(); if not TOpenView_FltDlg(P) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OV_FltDlg');
    end;
    [Test]
    procedure Fil_TR_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FltDlg"; P: TestPage "PAG OMm FltDlg";
    begin
        Clean(); P.Trap(); if not TryRun_FltDlg(Pg) then E('open') else begin R_FltDlg(P); W_FltDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_TR_FltDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FltDlg')]
    procedure Fil_MH_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FltDlg";
    begin
        Clean(); if not TryModal_FltDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_FltDlg');
    end;
    [Test]
    [HandlerFunctions('HP_FltDlg')]
    procedure Fil_PH_FltDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FltDlg";
    begin
        Clean(); if not TryRun_FltDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap FltDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_PH_FltDlg');
    end;
    [Test]
    procedure Fil_ON_FltNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FltNav";
    begin
        Clean(); if not TOpenNew_FltNav(P) then E('open') else begin R_FltNav(P); W_FltNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FltNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_FltNav');
    end;
    [Test]
    [HandlerFunctions('HM_FltNav')]
    procedure Fil_MH_FltNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FltNav";
    begin
        Clean(); if not TryModal_FltNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FltNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_FltNav');
    end;
    [Test]
    procedure Fil_ON_PkDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm PkDlg";
    begin
        Clean(); if not TOpenNew_PkDlg(P) then E('open') else begin R_PkDlg(P); W_PkDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_PkDlg');
    end;
    [Test]
    procedure Fil_OE_PkDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm PkDlg";
    begin
        Clean(); if not TOpenEdit_PkDlg(P) then E('open') else begin R_PkDlg(P); W_PkDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OE_PkDlg');
    end;
    [Test]
    procedure Fil_OV_PkDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm PkDlg";
    begin
        Clean(); if not TOpenView_PkDlg(P) then E('open') else begin R_PkDlg(P); W_PkDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OV_PkDlg');
    end;
    [Test]
    procedure Fil_TR_PkDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm PkDlg"; P: TestPage "PAG OMm PkDlg";
    begin
        Clean(); P.Trap(); if not TryRun_PkDlg(Pg) then E('open') else begin R_PkDlg(P); W_PkDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_TR_PkDlg');
    end;
    [Test]
    [HandlerFunctions('HM_PkDlg')]
    procedure Fil_MH_PkDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm PkDlg";
    begin
        Clean(); if not TryModal_PkDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_PkDlg');
    end;
    [Test]
    [HandlerFunctions('HP_PkDlg')]
    procedure Fil_PH_PkDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm PkDlg";
    begin
        Clean(); if not TryRun_PkDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap PkDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_PH_PkDlg');
    end;
    [Test]
    procedure Fil_ON_PkNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm PkNav";
    begin
        Clean(); if not TOpenNew_PkNav(P) then E('open') else begin R_PkNav(P); W_PkNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap PkNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_PkNav');
    end;
    [Test]
    [HandlerFunctions('HM_PkNav')]
    procedure Fil_MH_PkNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm PkNav";
    begin
        Clean(); if not TryModal_PkNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap PkNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_PkNav');
    end;
    [Test]
    procedure Fil_ON_RngDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm RngDlg";
    begin
        Clean(); if not TOpenNew_RngDlg(P) then E('open') else begin R_RngDlg(P); W_RngDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_RngDlg');
    end;
    [Test]
    procedure Fil_OE_RngDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm RngDlg";
    begin
        Clean(); if not TOpenEdit_RngDlg(P) then E('open') else begin R_RngDlg(P); W_RngDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OE_RngDlg');
    end;
    [Test]
    procedure Fil_OV_RngDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm RngDlg";
    begin
        Clean(); if not TOpenView_RngDlg(P) then E('open') else begin R_RngDlg(P); W_RngDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_OV_RngDlg');
    end;
    [Test]
    procedure Fil_TR_RngDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm RngDlg"; P: TestPage "PAG OMm RngDlg";
    begin
        Clean(); P.Trap(); if not TryRun_RngDlg(Pg) then E('open') else begin R_RngDlg(P); W_RngDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_TR_RngDlg');
    end;
    [Test]
    [HandlerFunctions('HM_RngDlg')]
    procedure Fil_MH_RngDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm RngDlg";
    begin
        Clean(); if not TryModal_RngDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_RngDlg');
    end;
    [Test]
    [HandlerFunctions('HP_RngDlg')]
    procedure Fil_PH_RngDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm RngDlg";
    begin
        Clean(); if not TryRun_RngDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap RngDlg;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_PH_RngDlg');
    end;
    [Test]
    procedure Fil_ON_RngNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm RngNav";
    begin
        Clean(); if not TOpenNew_RngNav(P) then E('open') else begin R_RngNav(P); W_RngNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap RngNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_ON_RngNav');
    end;
    [Test]
    [HandlerFunctions('HM_RngNav')]
    procedure Fil_MH_RngNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm RngNav";
    begin
        Clean(); if not TryModal_RngNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap RngNav;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Fil_MH_RngNav');
    end;
    [Test]
    procedure Rows_ON_DlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgNone";
    begin
        Init(); if not TOpenNew_DlgNone(P) then E('open') else begin R_DlgNone(P); W_DlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_ON_DlgNone');
    end;
    [Test]
    procedure Rows_OE_DlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgNone";
    begin
        Init(); if not TOpenEdit_DlgNone(P) then E('open') else begin R_DlgNone(P); W_DlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OE_DlgNone');
    end;
    [Test]
    procedure Rows_OV_DlgNone()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgNone";
    begin
        Init(); if not TOpenView_DlgNone(P) then E('open') else begin R_DlgNone(P); W_DlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_OV_DlgNone');
    end;
    [Test]
    procedure Rows_TR_DlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgNone"; P: TestPage "PAG OMm DlgNone";
    begin
        Init(); P.Trap(); if not TryRun_DlgNone(Pg) then E('open') else begin R_DlgNone(P); W_DlgNone(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;r1=Typed;n=0;', Saw, 'Rows_TR_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Rows_MH_DlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgNone";
    begin
        Init(); if not TryModal_DlgNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Rows_MH_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HP_DlgNone')]
    procedure Rows_PH_DlgNone()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgNone";
    begin
        Init(); if not TryRun_DlgNone(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Rows_PH_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Rows_AN_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_AN_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DlgNone - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Rows_AN_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Rows_AL_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_AL_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;n=1;', Saw, 'Rows_AL_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Rows_AV_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_AV_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=2;n=1;', Saw, 'Rows_AV_DlgNone');
    end;
    [Test]
    [HandlerFunctions('HM_DlgNone')]
    procedure Rows_AC_DlgNone()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Init(); L.OpenEdit(); if not TryAct_AC_DlgNone(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;note=NEW;nameE=Yes;set=ok;rows=3;n=1;', Saw, 'Rows_AC_DlgNone');
    end;
    [Test]
    procedure Find_ON_FindDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindDlg";
    begin
        Clean(); if not TOpenNew_FindDlg(P) then E('open') else begin R_FindDlg(P); W_FindDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_ON_FindDlg');
    end;
    [Test]
    procedure Find_OE_FindDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindDlg";
    begin
        Clean(); if not TOpenEdit_FindDlg(P) then E('open') else begin R_FindDlg(P); W_FindDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_OE_FindDlg');
    end;
    [Test]
    procedure Find_OV_FindDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindDlg";
    begin
        Clean(); if not TOpenView_FindDlg(P) then E('open') else begin R_FindDlg(P); W_FindDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_OV_FindDlg');
    end;
    [Test]
    procedure Find_TR_FindDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindDlg"; P: TestPage "PAG OMm FindDlg";
    begin
        Clean(); P.Trap(); if not TryRun_FindDlg(Pg) then E('open') else begin R_FindDlg(P); W_FindDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_TR_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FindDlg')]
    procedure Find_MH_FindDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindDlg";
    begin
        Clean(); if not TryModal_FindDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=2;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_MH_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HP_FindDlg')]
    procedure Find_PH_FindDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindDlg";
    begin
        Clean(); if not TryRun_FindDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_PH_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FindDlg')]
    procedure Find_AN_FindDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_FindDlg(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AN_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FindDlg')]
    procedure Find_AL_FindDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_FindDlg(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AL_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FindDlg')]
    procedure Find_AV_FindDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_FindDlg(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AV_FindDlg');
    end;
    [Test]
    [HandlerFunctions('HM_FindDlg')]
    procedure Find_AC_FindDlg()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_FindDlg(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;note=NEW;nameE=Yes;find=0;set=ok;rows=1;n=1;', Saw, 'Find_AC_FindDlg');
    end;
    [Test]
    procedure Find_ON_FindNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindNav";
    begin
        Clean(); if not TOpenNew_FindNav(P) then E('open') else begin R_FindNav(P); W_FindNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_ON_FindNav');
    end;
    [Test]
    procedure Find_OE_FindNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindNav";
    begin
        Clean(); if not TOpenEdit_FindNav(P) then E('open') else begin R_FindNav(P); W_FindNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_OE_FindNav');
    end;
    [Test]
    procedure Find_OV_FindNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm FindNav";
    begin
        Clean(); if not TOpenView_FindNav(P) then E('open') else begin R_FindNav(P); W_FindNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_OV_FindNav');
    end;
    [Test]
    procedure Find_TR_FindNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindNav"; P: TestPage "PAG OMm FindNav";
    begin
        Clean(); P.Trap(); if not TryRun_FindNav(Pg) then E('open') else begin R_FindNav(P); W_FindNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_TR_FindNav');
    end;
    [Test]
    [HandlerFunctions('HM_FindNav')]
    procedure Find_MH_FindNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindNav";
    begin
        Clean(); if not TryModal_FindNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=2;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_MH_FindNav');
    end;
    [Test]
    [HandlerFunctions('HP_FindNav')]
    procedure Find_PH_FindNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm FindNav";
    begin
        Clean(); if not TryRun_FindNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_PH_FindNav');
    end;
    [Test]
    [HandlerFunctions('HM_FindNav')]
    procedure Find_AN_FindNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AN_FindNav(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AN_FindNav');
    end;
    [Test]
    [HandlerFunctions('HM_FindNav')]
    procedure Find_AL_FindNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AL_FindNav(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AL_FindNav');
    end;
    [Test]
    [HandlerFunctions('HM_FindNav')]
    procedure Find_AV_FindNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AV_FindNav(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=No;find=1;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Find_AV_FindNav');
    end;
    [Test]
    [HandlerFunctions('HM_FindNav')]
    procedure Find_AC_FindNav()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_FindNav(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;note=NEW;nameE=Yes;find=0;set=ok;rows=1;n=1;', Saw, 'Find_AC_FindNav');
    end;
    [Test]
    procedure Cap_ON_DcfDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfDlg";
    begin
        Init(); if not TOpenNew_DcfDlg(P) then E('open') else begin R_DcfDlg(P); Nx_DcfDlg(P); W_DcfDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfDlg - R2;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_ON_DcfDlg');
    end;
    [Test]
    procedure Cap_OE_DcfDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfDlg";
    begin
        Init(); if not TOpenEdit_DcfDlg(P) then E('open') else begin R_DcfDlg(P); Nx_DcfDlg(P); W_DcfDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfDlg - R2;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DcfDlg');
    end;
    [Test]
    procedure Cap_OV_DcfDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfDlg";
    begin
        Init(); if not TOpenView_DcfDlg(P) then E('open') else begin R_DcfDlg(P); Nx_DcfDlg(P); W_DcfDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfDlg - R2;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OV_DcfDlg');
    end;
    [Test]
    procedure Cap_TR_DcfDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfDlg"; P: TestPage "PAG OMm DcfDlg";
    begin
        Init(); P.Trap(); if not TryRun_DcfDlg(Pg) then E('open') else begin R_DcfDlg(P); Nx_DcfDlg(P); W_DcfDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfDlg - R2;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_TR_DcfDlg');
    end;
    [Test]
    [HandlerFunctions('HM_DcfDlg')]
    procedure Cap_MH_DcfDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfDlg";
    begin
        Init(); if not TryModal_DcfDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DcfDlg');
    end;
    [Test]
    [HandlerFunctions('HP_DcfDlg')]
    procedure Cap_PH_DcfDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfDlg";
    begin
        Init(); if not TryRun_DcfDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=0;pe=Yes;cap=Cap DcfDlg - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_PH_DcfDlg');
    end;
    [Test]
    procedure Cap_ON_DcfNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfNav";
    begin
        Init(); if not TOpenNew_DcfNav(P) then E('open') else begin R_DcfNav(P); Nx_DcfNav(P); W_DcfNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_ON_DcfNav');
    end;
    [Test]
    procedure Cap_OE_DcfNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfNav";
    begin
        Init(); if not TOpenEdit_DcfNav(P) then E('open') else begin R_DcfNav(P); Nx_DcfNav(P); W_DcfNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DcfNav');
    end;
    [Test]
    procedure Cap_OV_DcfNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfNav";
    begin
        Init(); if not TOpenView_DcfNav(P) then E('open') else begin R_DcfNav(P); Nx_DcfNav(P); W_DcfNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OV_DcfNav');
    end;
    [Test]
    procedure Cap_TR_DcfNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfNav"; P: TestPage "PAG OMm DcfNav";
    begin
        Init(); P.Trap(); if not TryRun_DcfNav(Pg) then E('open') else begin R_DcfNav(P); Nx_DcfNav(P); W_DcfNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DcfNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_TR_DcfNav');
    end;
    [Test]
    [HandlerFunctions('HM_DcfNav')]
    procedure Cap_MH_DcfNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfNav";
    begin
        Init(); if not TryModal_DcfNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DcfNav');
    end;
    [Test]
    [HandlerFunctions('HP_DcfNav')]
    procedure Cap_PH_DcfNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfNav";
    begin
        Init(); if not TryRun_DcfNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=0;pe=Yes;cap=Cap DcfNav;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_PH_DcfNav');
    end;
    [Test]
    procedure Cap_ON_DceDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceDlg";
    begin
        Init(); if not TOpenNew_DceDlg(P) then E('open') else begin R_DceDlg(P); Nx_DceDlg(P); W_DceDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceDlg - Expr Second;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_ON_DceDlg');
    end;
    [Test]
    procedure Cap_OE_DceDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceDlg";
    begin
        Init(); if not TOpenEdit_DceDlg(P) then E('open') else begin R_DceDlg(P); Nx_DceDlg(P); W_DceDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceDlg - Expr Second;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DceDlg');
    end;
    [Test]
    procedure Cap_OV_DceDlg()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceDlg";
    begin
        Init(); if not TOpenView_DceDlg(P) then E('open') else begin R_DceDlg(P); Nx_DceDlg(P); W_DceDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceDlg - Expr Second;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OV_DceDlg');
    end;
    [Test]
    procedure Cap_TR_DceDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceDlg"; P: TestPage "PAG OMm DceDlg";
    begin
        Init(); P.Trap(); if not TryRun_DceDlg(Pg) then E('open') else begin R_DceDlg(P); Nx_DceDlg(P); W_DceDlg(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceDlg - Expr Second;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_TR_DceDlg');
    end;
    [Test]
    [HandlerFunctions('HM_DceDlg')]
    procedure Cap_MH_DceDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceDlg";
    begin
        Init(); if not TryModal_DceDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DceDlg');
    end;
    [Test]
    [HandlerFunctions('HP_DceDlg')]
    procedure Cap_PH_DceDlg()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceDlg";
    begin
        Init(); if not TryRun_DceDlg(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=0;pe=Yes;cap=Cap DceDlg - Expr First;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_PH_DceDlg');
    end;
    [Test]
    procedure Cap_ON_DceNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceNav";
    begin
        Init(); if not TOpenNew_DceNav(P) then E('open') else begin R_DceNav(P); Nx_DceNav(P); W_DceNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_ON_DceNav');
    end;
    [Test]
    procedure Cap_OE_DceNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceNav";
    begin
        Init(); if not TOpenEdit_DceNav(P) then E('open') else begin R_DceNav(P); Nx_DceNav(P); W_DceNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DceNav');
    end;
    [Test]
    procedure Cap_OV_DceNav()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceNav";
    begin
        Init(); if not TOpenView_DceNav(P) then E('open') else begin R_DceNav(P); Nx_DceNav(P); W_DceNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OV_DceNav');
    end;
    [Test]
    procedure Cap_TR_DceNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceNav"; P: TestPage "PAG OMm DceNav";
    begin
        Init(); P.Trap(); if not TryRun_DceNav(Pg) then E('open') else begin R_DceNav(P); Nx_DceNav(P); W_DceNav(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=Cap DceNav;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_TR_DceNav');
    end;
    [Test]
    [HandlerFunctions('HM_DceNav')]
    procedure Cap_MH_DceNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceNav";
    begin
        Init(); if not TryModal_DceNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DceNav');
    end;
    [Test]
    [HandlerFunctions('HP_DceNav')]
    procedure Cap_PH_DceNav()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceNav";
    begin
        Init(); if not TryRun_DceNav(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HP;last=;n0=0;pe=Yes;cap=Cap DceNav;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_PH_DceNav');
    end;
    [Test]
    procedure Cap_OE_DcfNoCap()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DcfNoCap";
    begin
        Init(); if not TOpenEdit_DcfNoCap(P) then E('open') else begin R_DcfNoCap(P); Nx_DcfNoCap(P); W_DcfNoCap(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMm DcfNoCap - R1;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=PAG OMm DcfNoCap - R2;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DcfNoCap');
    end;
    [Test]
    [HandlerFunctions('HM_DcfNoCap')]
    procedure Cap_MH_DcfNoCap()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DcfNoCap";
    begin
        Init(); if not TryModal_DcfNoCap(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=PAG OMm DcfNoCap - R1;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DcfNoCap');
    end;
    [Test]
    procedure Cap_OE_DceNoCap()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DceNoCap";
    begin
        Init(); if not TOpenEdit_DceNoCap(P) then E('open') else begin R_DceNoCap(P); Nx_DceNoCap(P); W_DceNoCap(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=;n0=0;pe=Yes;cap=PAG OMm DceNoCap - Expr First;no=R1;name=First;note=;nameE=Yes;next=Yes;cap=PAG OMm DceNoCap - Expr Second;no=R2;set=ok;rows=2;r1=First;n=0;', Saw, 'Cap_OE_DceNoCap');
    end;
    [Test]
    [HandlerFunctions('HM_DceNoCap')]
    procedure Cap_MH_DceNoCap()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DceNoCap";
    begin
        Init(); if not TryModal_DceNoCap(Pg) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=;n0=0;pe=Yes;cap=PAG OMm DceNoCap - Expr First;no=R1;name=First;note=;nameE=Yes;set=ok;rows=2;n=0;', Saw, 'Cap_MH_DceNoCap');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrE')]
    procedure Try_AC_NavErrE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavErrE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrE;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_NavErrE');
    end;
    [Test]
    [HandlerFunctions('HM_NavErrS')]
    procedure Try_AC_NavErrS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavErrS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=boom;n0=1;pe=Yes;cap=Cap NavErrS;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=1;', Saw, 'Try_AC_NavErrS');
    end;
    [Test]
    procedure Try_AC_NavTfE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavTfE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_NavTfE');
    end;
    [Test]
    procedure Try_AC_NavTfS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavTfS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Name must have a value in PAG OMs Row: No.=. It cannot be zero or empty.];n=1;', Saw, 'Try_AC_NavTfS');
    end;
    [Test]
    procedure Try_ON_NavGetE()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NavGetE";
    begin
        Clean(); if not TOpenNew_NavGetE(P) then E('open') else begin R_NavGetE(P); W_NavGetE(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetE;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_NavGetE');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetE')]
    procedure Try_AC_NavGetE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavGetE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap NavGetE;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_NavGetE');
    end;
    [Test]
    procedure Try_ON_NavGetS()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm NavGetS";
    begin
        Clean(); if not TOpenNew_NavGetS(P) then E('open') else begin R_NavGetS(P); W_NavGetS(P); end;
        S('n', Cnt.Get());
        Assert.AreEqual('last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=1;pe=Yes;cap=Cap NavGetS;no=;name=;note=;nameE=No;set=ERR[The row does not exist on the TestPage.];rows=0;n=1;', Saw, 'Try_ON_NavGetS');
    end;
    [Test]
    [HandlerFunctions('HM_NavGetS')]
    procedure Try_AC_NavGetS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavGetS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=HM;last=The PAG OMs Row does not exist. Identification fields and values: No.=''NOPE'';n0=2;pe=Yes;cap=Cap NavGetS;no=;name=;note=;nameE=Yes;set=ok;rows=1;n=2;', Saw, 'Try_AC_NavGetS');
    end;
    [Test]
    procedure Try_AC_NavDivE()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavDivE(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_NavDivE');
    end;
    [Test]
    procedure Try_AC_NavDivS()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); if not TryAct_AC_NavDivS(L) then E('open') else begin S('rows', Row.Count()); end;
        S('n', Cnt.Get());
        Assert.AreEqual('open=ERR[Attempted to divide by zero.];n=1;', Saw, 'Try_AC_NavDivS');
    end;
    [Test]
    procedure Ae_ON_DlgDivP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgDivP";
    begin
        Clean(); asserterror P.OpenNew(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_ON_DlgDivP');
    end;
    [Test]
    procedure Ae_OE_DlgDivP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgDivP";
    begin
        Clean(); asserterror P.OpenEdit(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_OE_DlgDivP');
    end;
    [Test]
    procedure Ae_OV_DlgDivP()
    var Row: Record "PAG OMs Row"; P: TestPage "PAG OMm DlgDivP";
    begin
        Clean(); asserterror P.OpenView(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_OV_DlgDivP');
    end;
    [Test]
    procedure Ae_TR_DlgDivP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivP"; P: TestPage "PAG OMm DlgDivP";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_TR_DlgDivP');
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivP')]
    procedure Ae_MH_DlgDivP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivP";
    begin
        Clean(); asserterror Pg.RunModal(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_MH_DlgDivP');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    [HandlerFunctions('HP_DlgDivP')]
    procedure Ae_PH_DlgDivP()
    var Row: Record "PAG OMs Row"; Pg: Page "PAG OMm DlgDivP";
    begin
        Clean(); asserterror Pg.Run(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_PH_DlgDivP');
        Init(); Page.Run(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivP,HP_DlgDivP')]
    procedure Ae_AN_DlgDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AN_DlgDivP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_AN_DlgDivP');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivP"); Page.Run(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivP,HP_DlgDivP')]
    procedure Ae_AL_DlgDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AL_DlgDivP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_AL_DlgDivP');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivP"); Page.Run(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    [HandlerFunctions('HM_DlgDivP,HP_DlgDivP')]
    procedure Ae_AV_DlgDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AV_DlgDivP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_AV_DlgDivP');
        Init(); Page.RunModal(Page::"PAG OMm DlgDivP"); Page.Run(Page::"PAG OMm DlgDivP");
    end;
    [Test]
    procedure Ae_AC_DlgDivP()
    var Row: Record "PAG OMs Row"; L: TestPage "PAG OMm Launch";
    begin
        Clean(); L.OpenEdit(); asserterror L.AC_DlgDivP.Invoke(); S('ae', GetLastErrorText());
        S('n', Cnt.Get());
        Assert.AreEqual('ae=Attempted to divide by zero.;n=1;', Saw, 'Ae_AC_DlgDivP');
    end;
    [TryFunction] local procedure Tpe_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgNone(var P: TestPage "PAG OMm DlgNone") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgNone(var P: TestPage "PAG OMm DlgNone") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgNone(var P: TestPage "PAG OMm DlgNone") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgNone(var P: TestPage "PAG OMm DlgNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgNone(var P: TestPage "PAG OMm DlgNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgNone(var P: TestPage "PAG OMm DlgNone") begin P.OpenView(); end;
    local procedure R_DlgNone(var P: TestPage "PAG OMm DlgNone")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgNone(P) then E('pe'); if not Tcap_DlgNone(P) then E('cap'); if not Tno_DlgNone(P) then E('no'); if not Tname_DlgNone(P) then E('name'); if not TnoteV_DlgNone(P) then E('noteV'); if not TnameE_DlgNone(P) then E('nameE'); 
    end;
    local procedure W_DlgNone(var P: TestPage "PAG OMm DlgNone")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgNone(P) then E('set') else S('set', 'ok'); if not TClose_DlgNone(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgNone(var Pg: Page "PAG OMm DlgNone") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgNone(var Pg: Page "PAG OMm DlgNone") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgNone(var P: TestPage "PAG OMm DlgNone")
    begin
        S('h', 'HM'); R_DlgNone(P); if not TSet_DlgNone(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgNone(var P: TestPage "PAG OMm DlgNone")
    begin
        S('h', 'HP'); R_DlgNone(P); if not TSet_DlgNone(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgNone(var L: TestPage "PAG OMm Launch") begin L.AN_DlgNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgNone(var L: TestPage "PAG OMm Launch") begin L.AL_DlgNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgNone(var L: TestPage "PAG OMm Launch") begin L.AV_DlgNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgNone(var L: TestPage "PAG OMm Launch") begin L.AC_DlgNone.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgErrP(var P: TestPage "PAG OMm DlgErrP") begin P.OpenView(); end;
    local procedure R_DlgErrP(var P: TestPage "PAG OMm DlgErrP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgErrP(P) then E('pe'); if not Tcap_DlgErrP(P) then E('cap'); if not Tno_DlgErrP(P) then E('no'); if not Tname_DlgErrP(P) then E('name'); if not TnoteV_DlgErrP(P) then E('noteV'); if not TnameE_DlgErrP(P) then E('nameE'); 
    end;
    local procedure W_DlgErrP(var P: TestPage "PAG OMm DlgErrP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgErrP(P) then E('set') else S('set', 'ok'); if not TClose_DlgErrP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgErrP(var Pg: Page "PAG OMm DlgErrP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgErrP(var Pg: Page "PAG OMm DlgErrP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgErrP(var P: TestPage "PAG OMm DlgErrP")
    begin
        S('h', 'HM'); R_DlgErrP(P); if not TSet_DlgErrP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgErrP(var P: TestPage "PAG OMm DlgErrP")
    begin
        S('h', 'HP'); R_DlgErrP(P); if not TSet_DlgErrP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgErrP(var L: TestPage "PAG OMm Launch") begin L.AN_DlgErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgErrP(var L: TestPage "PAG OMm Launch") begin L.AL_DlgErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgErrP(var L: TestPage "PAG OMm Launch") begin L.AV_DlgErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgErrP(var L: TestPage "PAG OMm Launch") begin L.AC_DlgErrP.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgErrE(var P: TestPage "PAG OMm DlgErrE") begin P.OpenView(); end;
    local procedure R_DlgErrE(var P: TestPage "PAG OMm DlgErrE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgErrE(P) then E('pe'); if not Tcap_DlgErrE(P) then E('cap'); if not Tno_DlgErrE(P) then E('no'); if not Tname_DlgErrE(P) then E('name'); if not TnoteV_DlgErrE(P) then E('noteV'); if not TnameE_DlgErrE(P) then E('nameE'); 
    end;
    local procedure W_DlgErrE(var P: TestPage "PAG OMm DlgErrE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgErrE(P) then E('set') else S('set', 'ok'); if not TClose_DlgErrE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgErrE(var Pg: Page "PAG OMm DlgErrE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgErrE(var Pg: Page "PAG OMm DlgErrE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgErrE(var P: TestPage "PAG OMm DlgErrE")
    begin
        S('h', 'HM'); R_DlgErrE(P); if not TSet_DlgErrE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgErrE(var P: TestPage "PAG OMm DlgErrE")
    begin
        S('h', 'HP'); R_DlgErrE(P); if not TSet_DlgErrE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgErrE(var L: TestPage "PAG OMm Launch") begin L.AN_DlgErrE.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgErrE(var L: TestPage "PAG OMm Launch") begin L.AL_DlgErrE.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgErrE(var L: TestPage "PAG OMm Launch") begin L.AV_DlgErrE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgErrE(var L: TestPage "PAG OMm Launch") begin L.AC_DlgErrE.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgErrS(var P: TestPage "PAG OMm DlgErrS") begin P.OpenView(); end;
    local procedure R_DlgErrS(var P: TestPage "PAG OMm DlgErrS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgErrS(P) then E('pe'); if not Tcap_DlgErrS(P) then E('cap'); if not Tno_DlgErrS(P) then E('no'); if not Tname_DlgErrS(P) then E('name'); if not TnoteV_DlgErrS(P) then E('noteV'); if not TnameE_DlgErrS(P) then E('nameE'); 
    end;
    local procedure W_DlgErrS(var P: TestPage "PAG OMm DlgErrS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgErrS(P) then E('set') else S('set', 'ok'); if not TClose_DlgErrS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgErrS(var Pg: Page "PAG OMm DlgErrS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgErrS(var Pg: Page "PAG OMm DlgErrS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgErrS(var P: TestPage "PAG OMm DlgErrS")
    begin
        S('h', 'HM'); R_DlgErrS(P); if not TSet_DlgErrS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgErrS(var P: TestPage "PAG OMm DlgErrS")
    begin
        S('h', 'HP'); R_DlgErrS(P); if not TSet_DlgErrS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgErrS(var L: TestPage "PAG OMm Launch") begin L.AN_DlgErrS.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgErrS(var L: TestPage "PAG OMm Launch") begin L.AL_DlgErrS.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgErrS(var L: TestPage "PAG OMm Launch") begin L.AV_DlgErrS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgErrS(var L: TestPage "PAG OMm Launch") begin L.AC_DlgErrS.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgTfP(var P: TestPage "PAG OMm DlgTfP") begin P.OpenView(); end;
    local procedure R_DlgTfP(var P: TestPage "PAG OMm DlgTfP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgTfP(P) then E('pe'); if not Tcap_DlgTfP(P) then E('cap'); if not Tno_DlgTfP(P) then E('no'); if not Tname_DlgTfP(P) then E('name'); if not TnoteV_DlgTfP(P) then E('noteV'); if not TnameE_DlgTfP(P) then E('nameE'); 
    end;
    local procedure W_DlgTfP(var P: TestPage "PAG OMm DlgTfP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgTfP(P) then E('set') else S('set', 'ok'); if not TClose_DlgTfP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgTfP(var Pg: Page "PAG OMm DlgTfP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgTfP(var Pg: Page "PAG OMm DlgTfP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgTfP(var P: TestPage "PAG OMm DlgTfP")
    begin
        S('h', 'HM'); R_DlgTfP(P); if not TSet_DlgTfP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgTfP(var P: TestPage "PAG OMm DlgTfP")
    begin
        S('h', 'HP'); R_DlgTfP(P); if not TSet_DlgTfP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgTfP(var L: TestPage "PAG OMm Launch") begin L.AN_DlgTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgTfP(var L: TestPage "PAG OMm Launch") begin L.AL_DlgTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgTfP(var L: TestPage "PAG OMm Launch") begin L.AV_DlgTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgTfP(var L: TestPage "PAG OMm Launch") begin L.AC_DlgTfP.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgTfE(var P: TestPage "PAG OMm DlgTfE") begin P.OpenView(); end;
    local procedure R_DlgTfE(var P: TestPage "PAG OMm DlgTfE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgTfE(P) then E('pe'); if not Tcap_DlgTfE(P) then E('cap'); if not Tno_DlgTfE(P) then E('no'); if not Tname_DlgTfE(P) then E('name'); if not TnoteV_DlgTfE(P) then E('noteV'); if not TnameE_DlgTfE(P) then E('nameE'); 
    end;
    local procedure W_DlgTfE(var P: TestPage "PAG OMm DlgTfE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgTfE(P) then E('set') else S('set', 'ok'); if not TClose_DlgTfE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgTfE(var Pg: Page "PAG OMm DlgTfE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgTfE(var Pg: Page "PAG OMm DlgTfE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgTfE(var P: TestPage "PAG OMm DlgTfE")
    begin
        S('h', 'HM'); R_DlgTfE(P); if not TSet_DlgTfE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgTfE(var P: TestPage "PAG OMm DlgTfE")
    begin
        S('h', 'HP'); R_DlgTfE(P); if not TSet_DlgTfE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgTfE(var L: TestPage "PAG OMm Launch") begin L.AN_DlgTfE.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgTfE(var L: TestPage "PAG OMm Launch") begin L.AL_DlgTfE.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgTfE(var L: TestPage "PAG OMm Launch") begin L.AV_DlgTfE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgTfE(var L: TestPage "PAG OMm Launch") begin L.AC_DlgTfE.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgTfS(var P: TestPage "PAG OMm DlgTfS") begin P.OpenView(); end;
    local procedure R_DlgTfS(var P: TestPage "PAG OMm DlgTfS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgTfS(P) then E('pe'); if not Tcap_DlgTfS(P) then E('cap'); if not Tno_DlgTfS(P) then E('no'); if not Tname_DlgTfS(P) then E('name'); if not TnoteV_DlgTfS(P) then E('noteV'); if not TnameE_DlgTfS(P) then E('nameE'); 
    end;
    local procedure W_DlgTfS(var P: TestPage "PAG OMm DlgTfS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgTfS(P) then E('set') else S('set', 'ok'); if not TClose_DlgTfS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgTfS(var Pg: Page "PAG OMm DlgTfS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgTfS(var Pg: Page "PAG OMm DlgTfS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgTfS(var P: TestPage "PAG OMm DlgTfS")
    begin
        S('h', 'HM'); R_DlgTfS(P); if not TSet_DlgTfS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgTfS(var P: TestPage "PAG OMm DlgTfS")
    begin
        S('h', 'HP'); R_DlgTfS(P); if not TSet_DlgTfS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgTfS(var L: TestPage "PAG OMm Launch") begin L.AN_DlgTfS.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgTfS(var L: TestPage "PAG OMm Launch") begin L.AL_DlgTfS.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgTfS(var L: TestPage "PAG OMm Launch") begin L.AV_DlgTfS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgTfS(var L: TestPage "PAG OMm Launch") begin L.AC_DlgTfS.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgGetP(var P: TestPage "PAG OMm DlgGetP") begin P.OpenView(); end;
    local procedure R_DlgGetP(var P: TestPage "PAG OMm DlgGetP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgGetP(P) then E('pe'); if not Tcap_DlgGetP(P) then E('cap'); if not Tno_DlgGetP(P) then E('no'); if not Tname_DlgGetP(P) then E('name'); if not TnoteV_DlgGetP(P) then E('noteV'); if not TnameE_DlgGetP(P) then E('nameE'); 
    end;
    local procedure W_DlgGetP(var P: TestPage "PAG OMm DlgGetP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgGetP(P) then E('set') else S('set', 'ok'); if not TClose_DlgGetP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgGetP(var Pg: Page "PAG OMm DlgGetP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgGetP(var Pg: Page "PAG OMm DlgGetP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgGetP(var P: TestPage "PAG OMm DlgGetP")
    begin
        S('h', 'HM'); R_DlgGetP(P); if not TSet_DlgGetP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgGetP(var P: TestPage "PAG OMm DlgGetP")
    begin
        S('h', 'HP'); R_DlgGetP(P); if not TSet_DlgGetP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgGetP(var L: TestPage "PAG OMm Launch") begin L.AN_DlgGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgGetP(var L: TestPage "PAG OMm Launch") begin L.AL_DlgGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgGetP(var L: TestPage "PAG OMm Launch") begin L.AV_DlgGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgGetP(var L: TestPage "PAG OMm Launch") begin L.AC_DlgGetP.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgGetE(var P: TestPage "PAG OMm DlgGetE") begin P.OpenView(); end;
    local procedure R_DlgGetE(var P: TestPage "PAG OMm DlgGetE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgGetE(P) then E('pe'); if not Tcap_DlgGetE(P) then E('cap'); if not Tno_DlgGetE(P) then E('no'); if not Tname_DlgGetE(P) then E('name'); if not TnoteV_DlgGetE(P) then E('noteV'); if not TnameE_DlgGetE(P) then E('nameE'); 
    end;
    local procedure W_DlgGetE(var P: TestPage "PAG OMm DlgGetE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgGetE(P) then E('set') else S('set', 'ok'); if not TClose_DlgGetE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgGetE(var Pg: Page "PAG OMm DlgGetE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgGetE(var Pg: Page "PAG OMm DlgGetE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgGetE(var P: TestPage "PAG OMm DlgGetE")
    begin
        S('h', 'HM'); R_DlgGetE(P); if not TSet_DlgGetE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgGetE(var P: TestPage "PAG OMm DlgGetE")
    begin
        S('h', 'HP'); R_DlgGetE(P); if not TSet_DlgGetE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgGetE(var L: TestPage "PAG OMm Launch") begin L.AN_DlgGetE.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgGetE(var L: TestPage "PAG OMm Launch") begin L.AL_DlgGetE.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgGetE(var L: TestPage "PAG OMm Launch") begin L.AV_DlgGetE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgGetE(var L: TestPage "PAG OMm Launch") begin L.AC_DlgGetE.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgGetS(var P: TestPage "PAG OMm DlgGetS") begin P.OpenView(); end;
    local procedure R_DlgGetS(var P: TestPage "PAG OMm DlgGetS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgGetS(P) then E('pe'); if not Tcap_DlgGetS(P) then E('cap'); if not Tno_DlgGetS(P) then E('no'); if not Tname_DlgGetS(P) then E('name'); if not TnoteV_DlgGetS(P) then E('noteV'); if not TnameE_DlgGetS(P) then E('nameE'); 
    end;
    local procedure W_DlgGetS(var P: TestPage "PAG OMm DlgGetS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgGetS(P) then E('set') else S('set', 'ok'); if not TClose_DlgGetS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgGetS(var Pg: Page "PAG OMm DlgGetS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgGetS(var Pg: Page "PAG OMm DlgGetS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgGetS(var P: TestPage "PAG OMm DlgGetS")
    begin
        S('h', 'HM'); R_DlgGetS(P); if not TSet_DlgGetS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgGetS(var P: TestPage "PAG OMm DlgGetS")
    begin
        S('h', 'HP'); R_DlgGetS(P); if not TSet_DlgGetS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgGetS(var L: TestPage "PAG OMm Launch") begin L.AN_DlgGetS.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgGetS(var L: TestPage "PAG OMm Launch") begin L.AL_DlgGetS.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgGetS(var L: TestPage "PAG OMm Launch") begin L.AV_DlgGetS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgGetS(var L: TestPage "PAG OMm Launch") begin L.AC_DlgGetS.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgDivP(var P: TestPage "PAG OMm DlgDivP") begin P.OpenView(); end;
    local procedure R_DlgDivP(var P: TestPage "PAG OMm DlgDivP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgDivP(P) then E('pe'); if not Tcap_DlgDivP(P) then E('cap'); if not Tno_DlgDivP(P) then E('no'); if not Tname_DlgDivP(P) then E('name'); if not TnoteV_DlgDivP(P) then E('noteV'); if not TnameE_DlgDivP(P) then E('nameE'); 
    end;
    local procedure W_DlgDivP(var P: TestPage "PAG OMm DlgDivP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgDivP(P) then E('set') else S('set', 'ok'); if not TClose_DlgDivP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgDivP(var Pg: Page "PAG OMm DlgDivP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgDivP(var Pg: Page "PAG OMm DlgDivP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgDivP(var P: TestPage "PAG OMm DlgDivP")
    begin
        S('h', 'HM'); R_DlgDivP(P); if not TSet_DlgDivP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgDivP(var P: TestPage "PAG OMm DlgDivP")
    begin
        S('h', 'HP'); R_DlgDivP(P); if not TSet_DlgDivP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgDivP(var L: TestPage "PAG OMm Launch") begin L.AN_DlgDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgDivP(var L: TestPage "PAG OMm Launch") begin L.AL_DlgDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgDivP(var L: TestPage "PAG OMm Launch") begin L.AV_DlgDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgDivP(var L: TestPage "PAG OMm Launch") begin L.AC_DlgDivP.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgDivE(var P: TestPage "PAG OMm DlgDivE") begin P.OpenView(); end;
    local procedure R_DlgDivE(var P: TestPage "PAG OMm DlgDivE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgDivE(P) then E('pe'); if not Tcap_DlgDivE(P) then E('cap'); if not Tno_DlgDivE(P) then E('no'); if not Tname_DlgDivE(P) then E('name'); if not TnoteV_DlgDivE(P) then E('noteV'); if not TnameE_DlgDivE(P) then E('nameE'); 
    end;
    local procedure W_DlgDivE(var P: TestPage "PAG OMm DlgDivE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgDivE(P) then E('set') else S('set', 'ok'); if not TClose_DlgDivE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgDivE(var Pg: Page "PAG OMm DlgDivE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgDivE(var Pg: Page "PAG OMm DlgDivE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgDivE(var P: TestPage "PAG OMm DlgDivE")
    begin
        S('h', 'HM'); R_DlgDivE(P); if not TSet_DlgDivE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgDivE(var P: TestPage "PAG OMm DlgDivE")
    begin
        S('h', 'HP'); R_DlgDivE(P); if not TSet_DlgDivE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgDivE(var L: TestPage "PAG OMm Launch") begin L.AN_DlgDivE.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgDivE(var L: TestPage "PAG OMm Launch") begin L.AL_DlgDivE.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgDivE(var L: TestPage "PAG OMm Launch") begin L.AV_DlgDivE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgDivE(var L: TestPage "PAG OMm Launch") begin L.AC_DlgDivE.Invoke(); end;
    [TryFunction] local procedure Tpe_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin P.Close(); end;
    [TryFunction] local procedure TNext_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DlgDivS(var P: TestPage "PAG OMm DlgDivS") begin P.OpenView(); end;
    local procedure R_DlgDivS(var P: TestPage "PAG OMm DlgDivS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DlgDivS(P) then E('pe'); if not Tcap_DlgDivS(P) then E('cap'); if not Tno_DlgDivS(P) then E('no'); if not Tname_DlgDivS(P) then E('name'); if not TnoteV_DlgDivS(P) then E('noteV'); if not TnameE_DlgDivS(P) then E('nameE'); 
    end;
    local procedure W_DlgDivS(var P: TestPage "PAG OMm DlgDivS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DlgDivS(P) then E('set') else S('set', 'ok'); if not TClose_DlgDivS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DlgDivS(var Pg: Page "PAG OMm DlgDivS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DlgDivS(var Pg: Page "PAG OMm DlgDivS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DlgDivS(var P: TestPage "PAG OMm DlgDivS")
    begin
        S('h', 'HM'); R_DlgDivS(P); if not TSet_DlgDivS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DlgDivS(var P: TestPage "PAG OMm DlgDivS")
    begin
        S('h', 'HP'); R_DlgDivS(P); if not TSet_DlgDivS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_DlgDivS(var L: TestPage "PAG OMm Launch") begin L.AN_DlgDivS.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_DlgDivS(var L: TestPage "PAG OMm Launch") begin L.AL_DlgDivS.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_DlgDivS(var L: TestPage "PAG OMm Launch") begin L.AV_DlgDivS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_DlgDivS(var L: TestPage "PAG OMm Launch") begin L.AC_DlgDivS.Invoke(); end;
    [TryFunction] local procedure Tpe_NavNone(var P: TestPage "PAG OMm NavNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavNone(var P: TestPage "PAG OMm NavNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavNone(var P: TestPage "PAG OMm NavNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavNone(var P: TestPage "PAG OMm NavNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavNone(var P: TestPage "PAG OMm NavNone") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavNone(var P: TestPage "PAG OMm NavNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavNone(var P: TestPage "PAG OMm NavNone") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavNone(var P: TestPage "PAG OMm NavNone") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavNone(var P: TestPage "PAG OMm NavNone") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavNone(var P: TestPage "PAG OMm NavNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavNone(var P: TestPage "PAG OMm NavNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavNone(var P: TestPage "PAG OMm NavNone") begin P.OpenView(); end;
    local procedure R_NavNone(var P: TestPage "PAG OMm NavNone")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavNone(P) then E('pe'); if not Tcap_NavNone(P) then E('cap'); if not Tno_NavNone(P) then E('no'); if not Tname_NavNone(P) then E('name'); if not TnoteV_NavNone(P) then E('noteV'); if not TnameE_NavNone(P) then E('nameE'); 
    end;
    local procedure W_NavNone(var P: TestPage "PAG OMm NavNone")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavNone(P) then E('set') else S('set', 'ok'); if not TClose_NavNone(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavNone(var Pg: Page "PAG OMm NavNone") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavNone(var Pg: Page "PAG OMm NavNone") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavNone(var P: TestPage "PAG OMm NavNone")
    begin
        S('h', 'HM'); R_NavNone(P); if not TSet_NavNone(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavNone(var P: TestPage "PAG OMm NavNone")
    begin
        S('h', 'HP'); R_NavNone(P); if not TSet_NavNone(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NavNone(var L: TestPage "PAG OMm Launch") begin L.AN_NavNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_NavNone(var L: TestPage "PAG OMm Launch") begin L.AL_NavNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_NavNone(var L: TestPage "PAG OMm Launch") begin L.AV_NavNone.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavNone(var L: TestPage "PAG OMm Launch") begin L.AC_NavNone.Invoke(); end;
    [TryFunction] local procedure Tpe_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavErrP(var P: TestPage "PAG OMm NavErrP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavErrP(var P: TestPage "PAG OMm NavErrP") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavErrP(var P: TestPage "PAG OMm NavErrP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavErrP(var P: TestPage "PAG OMm NavErrP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavErrP(var P: TestPage "PAG OMm NavErrP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavErrP(var P: TestPage "PAG OMm NavErrP") begin P.OpenView(); end;
    local procedure R_NavErrP(var P: TestPage "PAG OMm NavErrP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavErrP(P) then E('pe'); if not Tcap_NavErrP(P) then E('cap'); if not Tno_NavErrP(P) then E('no'); if not Tname_NavErrP(P) then E('name'); if not TnoteV_NavErrP(P) then E('noteV'); if not TnameE_NavErrP(P) then E('nameE'); 
    end;
    local procedure W_NavErrP(var P: TestPage "PAG OMm NavErrP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavErrP(P) then E('set') else S('set', 'ok'); if not TClose_NavErrP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavErrP(var Pg: Page "PAG OMm NavErrP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavErrP(var Pg: Page "PAG OMm NavErrP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavErrP(var P: TestPage "PAG OMm NavErrP")
    begin
        S('h', 'HM'); R_NavErrP(P); if not TSet_NavErrP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavErrP(var P: TestPage "PAG OMm NavErrP")
    begin
        S('h', 'HP'); R_NavErrP(P); if not TSet_NavErrP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NavErrP(var L: TestPage "PAG OMm Launch") begin L.AN_NavErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_NavErrP(var L: TestPage "PAG OMm Launch") begin L.AL_NavErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_NavErrP(var L: TestPage "PAG OMm Launch") begin L.AV_NavErrP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavErrP(var L: TestPage "PAG OMm Launch") begin L.AC_NavErrP.Invoke(); end;
    [TryFunction] local procedure Tpe_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavErrE(var P: TestPage "PAG OMm NavErrE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavErrE(var P: TestPage "PAG OMm NavErrE") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavErrE(var P: TestPage "PAG OMm NavErrE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavErrE(var P: TestPage "PAG OMm NavErrE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavErrE(var P: TestPage "PAG OMm NavErrE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavErrE(var P: TestPage "PAG OMm NavErrE") begin P.OpenView(); end;
    local procedure R_NavErrE(var P: TestPage "PAG OMm NavErrE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavErrE(P) then E('pe'); if not Tcap_NavErrE(P) then E('cap'); if not Tno_NavErrE(P) then E('no'); if not Tname_NavErrE(P) then E('name'); if not TnoteV_NavErrE(P) then E('noteV'); if not TnameE_NavErrE(P) then E('nameE'); 
    end;
    local procedure W_NavErrE(var P: TestPage "PAG OMm NavErrE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavErrE(P) then E('set') else S('set', 'ok'); if not TClose_NavErrE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavErrE(var Pg: Page "PAG OMm NavErrE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavErrE(var Pg: Page "PAG OMm NavErrE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavErrE(var P: TestPage "PAG OMm NavErrE")
    begin
        S('h', 'HM'); R_NavErrE(P); if not TSet_NavErrE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavErrE(var P: TestPage "PAG OMm NavErrE")
    begin
        S('h', 'HP'); R_NavErrE(P); if not TSet_NavErrE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavErrS(var P: TestPage "PAG OMm NavErrS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavErrS(var P: TestPage "PAG OMm NavErrS") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavErrS(var P: TestPage "PAG OMm NavErrS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavErrS(var P: TestPage "PAG OMm NavErrS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavErrS(var P: TestPage "PAG OMm NavErrS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavErrS(var P: TestPage "PAG OMm NavErrS") begin P.OpenView(); end;
    local procedure R_NavErrS(var P: TestPage "PAG OMm NavErrS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavErrS(P) then E('pe'); if not Tcap_NavErrS(P) then E('cap'); if not Tno_NavErrS(P) then E('no'); if not Tname_NavErrS(P) then E('name'); if not TnoteV_NavErrS(P) then E('noteV'); if not TnameE_NavErrS(P) then E('nameE'); 
    end;
    local procedure W_NavErrS(var P: TestPage "PAG OMm NavErrS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavErrS(P) then E('set') else S('set', 'ok'); if not TClose_NavErrS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavErrS(var Pg: Page "PAG OMm NavErrS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavErrS(var Pg: Page "PAG OMm NavErrS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavErrS(var P: TestPage "PAG OMm NavErrS")
    begin
        S('h', 'HM'); R_NavErrS(P); if not TSet_NavErrS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavErrS(var P: TestPage "PAG OMm NavErrS")
    begin
        S('h', 'HP'); R_NavErrS(P); if not TSet_NavErrS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavTfP(var P: TestPage "PAG OMm NavTfP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavTfP(var P: TestPage "PAG OMm NavTfP") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavTfP(var P: TestPage "PAG OMm NavTfP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavTfP(var P: TestPage "PAG OMm NavTfP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavTfP(var P: TestPage "PAG OMm NavTfP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavTfP(var P: TestPage "PAG OMm NavTfP") begin P.OpenView(); end;
    local procedure R_NavTfP(var P: TestPage "PAG OMm NavTfP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavTfP(P) then E('pe'); if not Tcap_NavTfP(P) then E('cap'); if not Tno_NavTfP(P) then E('no'); if not Tname_NavTfP(P) then E('name'); if not TnoteV_NavTfP(P) then E('noteV'); if not TnameE_NavTfP(P) then E('nameE'); 
    end;
    local procedure W_NavTfP(var P: TestPage "PAG OMm NavTfP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavTfP(P) then E('set') else S('set', 'ok'); if not TClose_NavTfP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavTfP(var Pg: Page "PAG OMm NavTfP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavTfP(var Pg: Page "PAG OMm NavTfP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavTfP(var P: TestPage "PAG OMm NavTfP")
    begin
        S('h', 'HM'); R_NavTfP(P); if not TSet_NavTfP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavTfP(var P: TestPage "PAG OMm NavTfP")
    begin
        S('h', 'HP'); R_NavTfP(P); if not TSet_NavTfP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NavTfP(var L: TestPage "PAG OMm Launch") begin L.AN_NavTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_NavTfP(var L: TestPage "PAG OMm Launch") begin L.AL_NavTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_NavTfP(var L: TestPage "PAG OMm Launch") begin L.AV_NavTfP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavTfP(var L: TestPage "PAG OMm Launch") begin L.AC_NavTfP.Invoke(); end;
    [TryFunction] local procedure Tpe_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavTfE(var P: TestPage "PAG OMm NavTfE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavTfE(var P: TestPage "PAG OMm NavTfE") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavTfE(var P: TestPage "PAG OMm NavTfE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavTfE(var P: TestPage "PAG OMm NavTfE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavTfE(var P: TestPage "PAG OMm NavTfE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavTfE(var P: TestPage "PAG OMm NavTfE") begin P.OpenView(); end;
    local procedure R_NavTfE(var P: TestPage "PAG OMm NavTfE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavTfE(P) then E('pe'); if not Tcap_NavTfE(P) then E('cap'); if not Tno_NavTfE(P) then E('no'); if not Tname_NavTfE(P) then E('name'); if not TnoteV_NavTfE(P) then E('noteV'); if not TnameE_NavTfE(P) then E('nameE'); 
    end;
    local procedure W_NavTfE(var P: TestPage "PAG OMm NavTfE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavTfE(P) then E('set') else S('set', 'ok'); if not TClose_NavTfE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavTfE(var Pg: Page "PAG OMm NavTfE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavTfE(var Pg: Page "PAG OMm NavTfE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavTfE(var P: TestPage "PAG OMm NavTfE")
    begin
        S('h', 'HM'); R_NavTfE(P); if not TSet_NavTfE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavTfE(var P: TestPage "PAG OMm NavTfE")
    begin
        S('h', 'HP'); R_NavTfE(P); if not TSet_NavTfE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavTfS(var P: TestPage "PAG OMm NavTfS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavTfS(var P: TestPage "PAG OMm NavTfS") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavTfS(var P: TestPage "PAG OMm NavTfS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavTfS(var P: TestPage "PAG OMm NavTfS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavTfS(var P: TestPage "PAG OMm NavTfS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavTfS(var P: TestPage "PAG OMm NavTfS") begin P.OpenView(); end;
    local procedure R_NavTfS(var P: TestPage "PAG OMm NavTfS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavTfS(P) then E('pe'); if not Tcap_NavTfS(P) then E('cap'); if not Tno_NavTfS(P) then E('no'); if not Tname_NavTfS(P) then E('name'); if not TnoteV_NavTfS(P) then E('noteV'); if not TnameE_NavTfS(P) then E('nameE'); 
    end;
    local procedure W_NavTfS(var P: TestPage "PAG OMm NavTfS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavTfS(P) then E('set') else S('set', 'ok'); if not TClose_NavTfS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavTfS(var Pg: Page "PAG OMm NavTfS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavTfS(var Pg: Page "PAG OMm NavTfS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavTfS(var P: TestPage "PAG OMm NavTfS")
    begin
        S('h', 'HM'); R_NavTfS(P); if not TSet_NavTfS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavTfS(var P: TestPage "PAG OMm NavTfS")
    begin
        S('h', 'HP'); R_NavTfS(P); if not TSet_NavTfS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavGetP(var P: TestPage "PAG OMm NavGetP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavGetP(var P: TestPage "PAG OMm NavGetP") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavGetP(var P: TestPage "PAG OMm NavGetP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavGetP(var P: TestPage "PAG OMm NavGetP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavGetP(var P: TestPage "PAG OMm NavGetP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavGetP(var P: TestPage "PAG OMm NavGetP") begin P.OpenView(); end;
    local procedure R_NavGetP(var P: TestPage "PAG OMm NavGetP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavGetP(P) then E('pe'); if not Tcap_NavGetP(P) then E('cap'); if not Tno_NavGetP(P) then E('no'); if not Tname_NavGetP(P) then E('name'); if not TnoteV_NavGetP(P) then E('noteV'); if not TnameE_NavGetP(P) then E('nameE'); 
    end;
    local procedure W_NavGetP(var P: TestPage "PAG OMm NavGetP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavGetP(P) then E('set') else S('set', 'ok'); if not TClose_NavGetP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavGetP(var Pg: Page "PAG OMm NavGetP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavGetP(var Pg: Page "PAG OMm NavGetP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavGetP(var P: TestPage "PAG OMm NavGetP")
    begin
        S('h', 'HM'); R_NavGetP(P); if not TSet_NavGetP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavGetP(var P: TestPage "PAG OMm NavGetP")
    begin
        S('h', 'HP'); R_NavGetP(P); if not TSet_NavGetP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NavGetP(var L: TestPage "PAG OMm Launch") begin L.AN_NavGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_NavGetP(var L: TestPage "PAG OMm Launch") begin L.AL_NavGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_NavGetP(var L: TestPage "PAG OMm Launch") begin L.AV_NavGetP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavGetP(var L: TestPage "PAG OMm Launch") begin L.AC_NavGetP.Invoke(); end;
    [TryFunction] local procedure Tpe_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavGetE(var P: TestPage "PAG OMm NavGetE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavGetE(var P: TestPage "PAG OMm NavGetE") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavGetE(var P: TestPage "PAG OMm NavGetE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavGetE(var P: TestPage "PAG OMm NavGetE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavGetE(var P: TestPage "PAG OMm NavGetE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavGetE(var P: TestPage "PAG OMm NavGetE") begin P.OpenView(); end;
    local procedure R_NavGetE(var P: TestPage "PAG OMm NavGetE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavGetE(P) then E('pe'); if not Tcap_NavGetE(P) then E('cap'); if not Tno_NavGetE(P) then E('no'); if not Tname_NavGetE(P) then E('name'); if not TnoteV_NavGetE(P) then E('noteV'); if not TnameE_NavGetE(P) then E('nameE'); 
    end;
    local procedure W_NavGetE(var P: TestPage "PAG OMm NavGetE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavGetE(P) then E('set') else S('set', 'ok'); if not TClose_NavGetE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavGetE(var Pg: Page "PAG OMm NavGetE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavGetE(var Pg: Page "PAG OMm NavGetE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavGetE(var P: TestPage "PAG OMm NavGetE")
    begin
        S('h', 'HM'); R_NavGetE(P); if not TSet_NavGetE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavGetE(var P: TestPage "PAG OMm NavGetE")
    begin
        S('h', 'HP'); R_NavGetE(P); if not TSet_NavGetE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavGetS(var P: TestPage "PAG OMm NavGetS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavGetS(var P: TestPage "PAG OMm NavGetS") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavGetS(var P: TestPage "PAG OMm NavGetS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavGetS(var P: TestPage "PAG OMm NavGetS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavGetS(var P: TestPage "PAG OMm NavGetS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavGetS(var P: TestPage "PAG OMm NavGetS") begin P.OpenView(); end;
    local procedure R_NavGetS(var P: TestPage "PAG OMm NavGetS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavGetS(P) then E('pe'); if not Tcap_NavGetS(P) then E('cap'); if not Tno_NavGetS(P) then E('no'); if not Tname_NavGetS(P) then E('name'); if not TnoteV_NavGetS(P) then E('noteV'); if not TnameE_NavGetS(P) then E('nameE'); 
    end;
    local procedure W_NavGetS(var P: TestPage "PAG OMm NavGetS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavGetS(P) then E('set') else S('set', 'ok'); if not TClose_NavGetS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavGetS(var Pg: Page "PAG OMm NavGetS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavGetS(var Pg: Page "PAG OMm NavGetS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavGetS(var P: TestPage "PAG OMm NavGetS")
    begin
        S('h', 'HM'); R_NavGetS(P); if not TSet_NavGetS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavGetS(var P: TestPage "PAG OMm NavGetS")
    begin
        S('h', 'HP'); R_NavGetS(P); if not TSet_NavGetS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavDivP(var P: TestPage "PAG OMm NavDivP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavDivP(var P: TestPage "PAG OMm NavDivP") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavDivP(var P: TestPage "PAG OMm NavDivP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavDivP(var P: TestPage "PAG OMm NavDivP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavDivP(var P: TestPage "PAG OMm NavDivP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavDivP(var P: TestPage "PAG OMm NavDivP") begin P.OpenView(); end;
    local procedure R_NavDivP(var P: TestPage "PAG OMm NavDivP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavDivP(P) then E('pe'); if not Tcap_NavDivP(P) then E('cap'); if not Tno_NavDivP(P) then E('no'); if not Tname_NavDivP(P) then E('name'); if not TnoteV_NavDivP(P) then E('noteV'); if not TnameE_NavDivP(P) then E('nameE'); 
    end;
    local procedure W_NavDivP(var P: TestPage "PAG OMm NavDivP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavDivP(P) then E('set') else S('set', 'ok'); if not TClose_NavDivP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavDivP(var Pg: Page "PAG OMm NavDivP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavDivP(var Pg: Page "PAG OMm NavDivP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavDivP(var P: TestPage "PAG OMm NavDivP")
    begin
        S('h', 'HM'); R_NavDivP(P); if not TSet_NavDivP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavDivP(var P: TestPage "PAG OMm NavDivP")
    begin
        S('h', 'HP'); R_NavDivP(P); if not TSet_NavDivP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NavDivP(var L: TestPage "PAG OMm Launch") begin L.AN_NavDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_NavDivP(var L: TestPage "PAG OMm Launch") begin L.AL_NavDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_NavDivP(var L: TestPage "PAG OMm Launch") begin L.AV_NavDivP.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavDivP(var L: TestPage "PAG OMm Launch") begin L.AC_NavDivP.Invoke(); end;
    [TryFunction] local procedure Tpe_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavDivE(var P: TestPage "PAG OMm NavDivE") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavDivE(var P: TestPage "PAG OMm NavDivE") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavDivE(var P: TestPage "PAG OMm NavDivE") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavDivE(var P: TestPage "PAG OMm NavDivE") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavDivE(var P: TestPage "PAG OMm NavDivE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavDivE(var P: TestPage "PAG OMm NavDivE") begin P.OpenView(); end;
    local procedure R_NavDivE(var P: TestPage "PAG OMm NavDivE")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavDivE(P) then E('pe'); if not Tcap_NavDivE(P) then E('cap'); if not Tno_NavDivE(P) then E('no'); if not Tname_NavDivE(P) then E('name'); if not TnoteV_NavDivE(P) then E('noteV'); if not TnameE_NavDivE(P) then E('nameE'); 
    end;
    local procedure W_NavDivE(var P: TestPage "PAG OMm NavDivE")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavDivE(P) then E('set') else S('set', 'ok'); if not TClose_NavDivE(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavDivE(var Pg: Page "PAG OMm NavDivE") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavDivE(var Pg: Page "PAG OMm NavDivE") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavDivE(var P: TestPage "PAG OMm NavDivE")
    begin
        S('h', 'HM'); R_NavDivE(P); if not TSet_NavDivE(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavDivE(var P: TestPage "PAG OMm NavDivE")
    begin
        S('h', 'HP'); R_NavDivE(P); if not TSet_NavDivE(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NavDivS(var P: TestPage "PAG OMm NavDivS") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NavDivS(var P: TestPage "PAG OMm NavDivS") begin P.Close(); end;
    [TryFunction] local procedure TNext_NavDivS(var P: TestPage "PAG OMm NavDivS") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NavDivS(var P: TestPage "PAG OMm NavDivS") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NavDivS(var P: TestPage "PAG OMm NavDivS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NavDivS(var P: TestPage "PAG OMm NavDivS") begin P.OpenView(); end;
    local procedure R_NavDivS(var P: TestPage "PAG OMm NavDivS")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NavDivS(P) then E('pe'); if not Tcap_NavDivS(P) then E('cap'); if not Tno_NavDivS(P) then E('no'); if not Tname_NavDivS(P) then E('name'); if not TnoteV_NavDivS(P) then E('noteV'); if not TnameE_NavDivS(P) then E('nameE'); 
    end;
    local procedure W_NavDivS(var P: TestPage "PAG OMm NavDivS")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NavDivS(P) then E('set') else S('set', 'ok'); if not TClose_NavDivS(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NavDivS(var Pg: Page "PAG OMm NavDivS") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NavDivS(var Pg: Page "PAG OMm NavDivS") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NavDivS(var P: TestPage "PAG OMm NavDivS")
    begin
        S('h', 'HM'); R_NavDivS(P); if not TSet_NavDivS(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NavDivS(var P: TestPage "PAG OMm NavDivS")
    begin
        S('h', 'HP'); R_NavDivS(P); if not TSet_NavDivS(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin P.Close(); end;
    [TryFunction] local procedure TNext_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NoCapNone(var P: TestPage "PAG OMm NoCapNone") begin P.OpenView(); end;
    local procedure R_NoCapNone(var P: TestPage "PAG OMm NoCapNone")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NoCapNone(P) then E('pe'); if not Tcap_NoCapNone(P) then E('cap'); if not Tno_NoCapNone(P) then E('no'); if not Tname_NoCapNone(P) then E('name'); if not TnoteV_NoCapNone(P) then E('noteV'); if not TnameE_NoCapNone(P) then E('nameE'); 
    end;
    local procedure W_NoCapNone(var P: TestPage "PAG OMm NoCapNone")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NoCapNone(P) then E('set') else S('set', 'ok'); if not TClose_NoCapNone(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NoCapNone(var Pg: Page "PAG OMm NoCapNone") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NoCapNone(var Pg: Page "PAG OMm NoCapNone") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NoCapNone(var P: TestPage "PAG OMm NoCapNone")
    begin
        S('h', 'HM'); R_NoCapNone(P); if not TSet_NoCapNone(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NoCapNone(var P: TestPage "PAG OMm NoCapNone")
    begin
        S('h', 'HP'); R_NoCapNone(P); if not TSet_NoCapNone(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NoCapNone(var L: TestPage "PAG OMm Launch") begin L.AN_NoCapNone.Invoke(); end;
    [TryFunction] local procedure Tpe_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin P.Close(); end;
    [TryFunction] local procedure TNext_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP") begin P.OpenView(); end;
    local procedure R_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_NoCapTfP(P) then E('pe'); if not Tcap_NoCapTfP(P) then E('cap'); if not Tno_NoCapTfP(P) then E('no'); if not Tname_NoCapTfP(P) then E('name'); if not TnoteV_NoCapTfP(P) then E('noteV'); if not TnameE_NoCapTfP(P) then E('nameE'); 
    end;
    local procedure W_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_NoCapTfP(P) then E('set') else S('set', 'ok'); if not TClose_NoCapTfP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_NoCapTfP(var Pg: Page "PAG OMm NoCapTfP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_NoCapTfP(var Pg: Page "PAG OMm NoCapTfP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP")
    begin
        S('h', 'HM'); R_NoCapTfP(P); if not TSet_NoCapTfP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_NoCapTfP(var P: TestPage "PAG OMm NoCapTfP")
    begin
        S('h', 'HP'); R_NoCapTfP(P); if not TSet_NoCapTfP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_NoCapTfP(var L: TestPage "PAG OMm Launch") begin L.AN_NoCapTfP.Invoke(); end;
    [TryFunction] local procedure Tpe_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Toth_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('oth', P.OtherF.Value()); end;
    [TryFunction] local procedure TSetNote_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.NoteF.SetValue('x'); end;
    [TryFunction] local procedure TSet_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.Close(); end;
    [TryFunction] local procedure TNext_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone") begin P.OpenView(); end;
    local procedure R_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_VarDlgNone(P) then E('pe'); if not Tcap_VarDlgNone(P) then E('cap'); if not Tno_VarDlgNone(P) then E('no'); if not Tname_VarDlgNone(P) then E('name'); if not TnoteV_VarDlgNone(P) then E('noteV'); if not TnameE_VarDlgNone(P) then E('nameE'); if not Toth_VarDlgNone(P) then E('oth'); if not TSetNote_VarDlgNone(P) then E('setnote') else S('setnote', 'ok'); if not TnoteV_VarDlgNone(P) then E('note2'); if not Toth_VarDlgNone(P) then E('oth2'); 
    end;
    local procedure W_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_VarDlgNone(P) then E('set') else S('set', 'ok'); if not TClose_VarDlgNone(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_VarDlgNone(var Pg: Page "PAG OMm VarDlgNone") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_VarDlgNone(var Pg: Page "PAG OMm VarDlgNone") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone")
    begin
        S('h', 'HM'); R_VarDlgNone(P); if not TSet_VarDlgNone(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_VarDlgNone(var P: TestPage "PAG OMm VarDlgNone")
    begin
        S('h', 'HP'); R_VarDlgNone(P); if not TSet_VarDlgNone(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_VarDlgNone(var L: TestPage "PAG OMm Launch") begin L.AN_VarDlgNone.Invoke(); end;
    [TryFunction] local procedure Tpe_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Toth_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('oth', P.OtherF.Value()); end;
    [TryFunction] local procedure TSetNote_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.NoteF.SetValue('x'); end;
    [TryFunction] local procedure TSet_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.Close(); end;
    [TryFunction] local procedure TNext_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP") begin P.OpenView(); end;
    local procedure R_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_VarDlgErrP(P) then E('pe'); if not Tcap_VarDlgErrP(P) then E('cap'); if not Tno_VarDlgErrP(P) then E('no'); if not Tname_VarDlgErrP(P) then E('name'); if not TnoteV_VarDlgErrP(P) then E('noteV'); if not TnameE_VarDlgErrP(P) then E('nameE'); if not Toth_VarDlgErrP(P) then E('oth'); if not TSetNote_VarDlgErrP(P) then E('setnote') else S('setnote', 'ok'); if not TnoteV_VarDlgErrP(P) then E('note2'); if not Toth_VarDlgErrP(P) then E('oth2'); 
    end;
    local procedure W_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_VarDlgErrP(P) then E('set') else S('set', 'ok'); if not TClose_VarDlgErrP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_VarDlgErrP(var Pg: Page "PAG OMm VarDlgErrP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_VarDlgErrP(var Pg: Page "PAG OMm VarDlgErrP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP")
    begin
        S('h', 'HM'); R_VarDlgErrP(P); if not TSet_VarDlgErrP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_VarDlgErrP(var P: TestPage "PAG OMm VarDlgErrP")
    begin
        S('h', 'HP'); R_VarDlgErrP(P); if not TSet_VarDlgErrP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_VarDlgErrP(var L: TestPage "PAG OMm Launch") begin L.AN_VarDlgErrP.Invoke(); end;
    [TryFunction] local procedure Tpe_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Toth_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('oth', P.OtherF.Value()); end;
    [TryFunction] local procedure TSetNote_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.NoteF.SetValue('x'); end;
    [TryFunction] local procedure TSet_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.Close(); end;
    [TryFunction] local procedure TNext_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_VarNavNone(var P: TestPage "PAG OMm VarNavNone") begin P.OpenView(); end;
    local procedure R_VarNavNone(var P: TestPage "PAG OMm VarNavNone")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_VarNavNone(P) then E('pe'); if not Tcap_VarNavNone(P) then E('cap'); if not Tno_VarNavNone(P) then E('no'); if not Tname_VarNavNone(P) then E('name'); if not TnoteV_VarNavNone(P) then E('noteV'); if not TnameE_VarNavNone(P) then E('nameE'); if not Toth_VarNavNone(P) then E('oth'); if not TSetNote_VarNavNone(P) then E('setnote') else S('setnote', 'ok'); if not TnoteV_VarNavNone(P) then E('note2'); if not Toth_VarNavNone(P) then E('oth2'); 
    end;
    local procedure W_VarNavNone(var P: TestPage "PAG OMm VarNavNone")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_VarNavNone(P) then E('set') else S('set', 'ok'); if not TClose_VarNavNone(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_VarNavNone(var Pg: Page "PAG OMm VarNavNone") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_VarNavNone(var Pg: Page "PAG OMm VarNavNone") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_VarNavNone(var P: TestPage "PAG OMm VarNavNone")
    begin
        S('h', 'HM'); R_VarNavNone(P); if not TSet_VarNavNone(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_VarNavNone(var P: TestPage "PAG OMm VarNavNone")
    begin
        S('h', 'HP'); R_VarNavNone(P); if not TSet_VarNavNone(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Toth_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('oth', P.OtherF.Value()); end;
    [TryFunction] local procedure TSetNote_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.NoteF.SetValue('x'); end;
    [TryFunction] local procedure TSet_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.Close(); end;
    [TryFunction] local procedure TNext_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP") begin P.OpenView(); end;
    local procedure R_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_VarNavErrP(P) then E('pe'); if not Tcap_VarNavErrP(P) then E('cap'); if not Tno_VarNavErrP(P) then E('no'); if not Tname_VarNavErrP(P) then E('name'); if not TnoteV_VarNavErrP(P) then E('noteV'); if not TnameE_VarNavErrP(P) then E('nameE'); if not Toth_VarNavErrP(P) then E('oth'); if not TSetNote_VarNavErrP(P) then E('setnote') else S('setnote', 'ok'); if not TnoteV_VarNavErrP(P) then E('note2'); if not Toth_VarNavErrP(P) then E('oth2'); 
    end;
    local procedure W_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_VarNavErrP(P) then E('set') else S('set', 'ok'); if not TClose_VarNavErrP(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_VarNavErrP(var Pg: Page "PAG OMm VarNavErrP") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_VarNavErrP(var Pg: Page "PAG OMm VarNavErrP") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP")
    begin
        S('h', 'HM'); R_VarNavErrP(P); if not TSet_VarNavErrP(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_VarNavErrP(var P: TestPage "PAG OMm VarNavErrP")
    begin
        S('h', 'HP'); R_VarNavErrP(P); if not TSet_VarNavErrP(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_StvDlg(var P: TestPage "PAG OMm StvDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_StvDlg(var P: TestPage "PAG OMm StvDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_StvDlg(var P: TestPage "PAG OMm StvDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_StvDlg(var P: TestPage "PAG OMm StvDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_StvDlg(var P: TestPage "PAG OMm StvDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_StvDlg(var P: TestPage "PAG OMm StvDlg") begin P.OpenView(); end;
    local procedure R_StvDlg(var P: TestPage "PAG OMm StvDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_StvDlg(P) then E('pe'); if not Tcap_StvDlg(P) then E('cap'); if not Tno_StvDlg(P) then E('no'); if not Tname_StvDlg(P) then E('name'); if not TnoteV_StvDlg(P) then E('noteV'); if not TnameE_StvDlg(P) then E('nameE'); 
    end;
    local procedure W_StvDlg(var P: TestPage "PAG OMm StvDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_StvDlg(P) then E('set') else S('set', 'ok'); if not TClose_StvDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_StvDlg(var Pg: Page "PAG OMm StvDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_StvDlg(var Pg: Page "PAG OMm StvDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_StvDlg(var P: TestPage "PAG OMm StvDlg")
    begin
        S('h', 'HM'); R_StvDlg(P); if not TSet_StvDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_StvDlg(var P: TestPage "PAG OMm StvDlg")
    begin
        S('h', 'HP'); R_StvDlg(P); if not TSet_StvDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_StvNav(var P: TestPage "PAG OMm StvNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_StvNav(var P: TestPage "PAG OMm StvNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_StvNav(var P: TestPage "PAG OMm StvNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_StvNav(var P: TestPage "PAG OMm StvNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_StvNav(var P: TestPage "PAG OMm StvNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_StvNav(var P: TestPage "PAG OMm StvNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_StvNav(var P: TestPage "PAG OMm StvNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_StvNav(var P: TestPage "PAG OMm StvNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_StvNav(var P: TestPage "PAG OMm StvNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_StvNav(var P: TestPage "PAG OMm StvNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_StvNav(var P: TestPage "PAG OMm StvNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_StvNav(var P: TestPage "PAG OMm StvNav") begin P.OpenView(); end;
    local procedure R_StvNav(var P: TestPage "PAG OMm StvNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_StvNav(P) then E('pe'); if not Tcap_StvNav(P) then E('cap'); if not Tno_StvNav(P) then E('no'); if not Tname_StvNav(P) then E('name'); if not TnoteV_StvNav(P) then E('noteV'); if not TnameE_StvNav(P) then E('nameE'); 
    end;
    local procedure W_StvNav(var P: TestPage "PAG OMm StvNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_StvNav(P) then E('set') else S('set', 'ok'); if not TClose_StvNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_StvNav(var Pg: Page "PAG OMm StvNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_StvNav(var Pg: Page "PAG OMm StvNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_StvNav(var P: TestPage "PAG OMm StvNav")
    begin
        S('h', 'HM'); R_StvNav(P); if not TSet_StvNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_StvNav(var P: TestPage "PAG OMm StvNav")
    begin
        S('h', 'HP'); R_StvNav(P); if not TSet_StvNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FltDlg(var P: TestPage "PAG OMm FltDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FltDlg(var P: TestPage "PAG OMm FltDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_FltDlg(var P: TestPage "PAG OMm FltDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_FltDlg(var P: TestPage "PAG OMm FltDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FltDlg(var P: TestPage "PAG OMm FltDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FltDlg(var P: TestPage "PAG OMm FltDlg") begin P.OpenView(); end;
    local procedure R_FltDlg(var P: TestPage "PAG OMm FltDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_FltDlg(P) then E('pe'); if not Tcap_FltDlg(P) then E('cap'); if not Tno_FltDlg(P) then E('no'); if not Tname_FltDlg(P) then E('name'); if not TnoteV_FltDlg(P) then E('noteV'); if not TnameE_FltDlg(P) then E('nameE'); 
    end;
    local procedure W_FltDlg(var P: TestPage "PAG OMm FltDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FltDlg(P) then E('set') else S('set', 'ok'); if not TClose_FltDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_FltDlg(var Pg: Page "PAG OMm FltDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FltDlg(var Pg: Page "PAG OMm FltDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_FltDlg(var P: TestPage "PAG OMm FltDlg")
    begin
        S('h', 'HM'); R_FltDlg(P); if not TSet_FltDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_FltDlg(var P: TestPage "PAG OMm FltDlg")
    begin
        S('h', 'HP'); R_FltDlg(P); if not TSet_FltDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_FltNav(var P: TestPage "PAG OMm FltNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FltNav(var P: TestPage "PAG OMm FltNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FltNav(var P: TestPage "PAG OMm FltNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FltNav(var P: TestPage "PAG OMm FltNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_FltNav(var P: TestPage "PAG OMm FltNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_FltNav(var P: TestPage "PAG OMm FltNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FltNav(var P: TestPage "PAG OMm FltNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FltNav(var P: TestPage "PAG OMm FltNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_FltNav(var P: TestPage "PAG OMm FltNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_FltNav(var P: TestPage "PAG OMm FltNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FltNav(var P: TestPage "PAG OMm FltNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FltNav(var P: TestPage "PAG OMm FltNav") begin P.OpenView(); end;
    local procedure R_FltNav(var P: TestPage "PAG OMm FltNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_FltNav(P) then E('pe'); if not Tcap_FltNav(P) then E('cap'); if not Tno_FltNav(P) then E('no'); if not Tname_FltNav(P) then E('name'); if not TnoteV_FltNav(P) then E('noteV'); if not TnameE_FltNav(P) then E('nameE'); 
    end;
    local procedure W_FltNav(var P: TestPage "PAG OMm FltNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FltNav(P) then E('set') else S('set', 'ok'); if not TClose_FltNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_FltNav(var Pg: Page "PAG OMm FltNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FltNav(var Pg: Page "PAG OMm FltNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_FltNav(var P: TestPage "PAG OMm FltNav")
    begin
        S('h', 'HM'); R_FltNav(P); if not TSet_FltNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_FltNav(var P: TestPage "PAG OMm FltNav")
    begin
        S('h', 'HP'); R_FltNav(P); if not TSet_FltNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_PkDlg(var P: TestPage "PAG OMm PkDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_PkDlg(var P: TestPage "PAG OMm PkDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_PkDlg(var P: TestPage "PAG OMm PkDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_PkDlg(var P: TestPage "PAG OMm PkDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_PkDlg(var P: TestPage "PAG OMm PkDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_PkDlg(var P: TestPage "PAG OMm PkDlg") begin P.OpenView(); end;
    local procedure R_PkDlg(var P: TestPage "PAG OMm PkDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_PkDlg(P) then E('pe'); if not Tcap_PkDlg(P) then E('cap'); if not Tno_PkDlg(P) then E('no'); if not Tname_PkDlg(P) then E('name'); if not TnoteV_PkDlg(P) then E('noteV'); if not TnameE_PkDlg(P) then E('nameE'); 
    end;
    local procedure W_PkDlg(var P: TestPage "PAG OMm PkDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_PkDlg(P) then E('set') else S('set', 'ok'); if not TClose_PkDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_PkDlg(var Pg: Page "PAG OMm PkDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_PkDlg(var Pg: Page "PAG OMm PkDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_PkDlg(var P: TestPage "PAG OMm PkDlg")
    begin
        S('h', 'HM'); R_PkDlg(P); if not TSet_PkDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_PkDlg(var P: TestPage "PAG OMm PkDlg")
    begin
        S('h', 'HP'); R_PkDlg(P); if not TSet_PkDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_PkNav(var P: TestPage "PAG OMm PkNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_PkNav(var P: TestPage "PAG OMm PkNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_PkNav(var P: TestPage "PAG OMm PkNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_PkNav(var P: TestPage "PAG OMm PkNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_PkNav(var P: TestPage "PAG OMm PkNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_PkNav(var P: TestPage "PAG OMm PkNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_PkNav(var P: TestPage "PAG OMm PkNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_PkNav(var P: TestPage "PAG OMm PkNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_PkNav(var P: TestPage "PAG OMm PkNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_PkNav(var P: TestPage "PAG OMm PkNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_PkNav(var P: TestPage "PAG OMm PkNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_PkNav(var P: TestPage "PAG OMm PkNav") begin P.OpenView(); end;
    local procedure R_PkNav(var P: TestPage "PAG OMm PkNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_PkNav(P) then E('pe'); if not Tcap_PkNav(P) then E('cap'); if not Tno_PkNav(P) then E('no'); if not Tname_PkNav(P) then E('name'); if not TnoteV_PkNav(P) then E('noteV'); if not TnameE_PkNav(P) then E('nameE'); 
    end;
    local procedure W_PkNav(var P: TestPage "PAG OMm PkNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_PkNav(P) then E('set') else S('set', 'ok'); if not TClose_PkNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_PkNav(var Pg: Page "PAG OMm PkNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_PkNav(var Pg: Page "PAG OMm PkNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_PkNav(var P: TestPage "PAG OMm PkNav")
    begin
        S('h', 'HM'); R_PkNav(P); if not TSet_PkNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_PkNav(var P: TestPage "PAG OMm PkNav")
    begin
        S('h', 'HP'); R_PkNav(P); if not TSet_PkNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RngDlg(var P: TestPage "PAG OMm RngDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RngDlg(var P: TestPage "PAG OMm RngDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_RngDlg(var P: TestPage "PAG OMm RngDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_RngDlg(var P: TestPage "PAG OMm RngDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RngDlg(var P: TestPage "PAG OMm RngDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RngDlg(var P: TestPage "PAG OMm RngDlg") begin P.OpenView(); end;
    local procedure R_RngDlg(var P: TestPage "PAG OMm RngDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_RngDlg(P) then E('pe'); if not Tcap_RngDlg(P) then E('cap'); if not Tno_RngDlg(P) then E('no'); if not Tname_RngDlg(P) then E('name'); if not TnoteV_RngDlg(P) then E('noteV'); if not TnameE_RngDlg(P) then E('nameE'); 
    end;
    local procedure W_RngDlg(var P: TestPage "PAG OMm RngDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RngDlg(P) then E('set') else S('set', 'ok'); if not TClose_RngDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_RngDlg(var Pg: Page "PAG OMm RngDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RngDlg(var Pg: Page "PAG OMm RngDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_RngDlg(var P: TestPage "PAG OMm RngDlg")
    begin
        S('h', 'HM'); R_RngDlg(P); if not TSet_RngDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_RngDlg(var P: TestPage "PAG OMm RngDlg")
    begin
        S('h', 'HP'); R_RngDlg(P); if not TSet_RngDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_RngNav(var P: TestPage "PAG OMm RngNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_RngNav(var P: TestPage "PAG OMm RngNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_RngNav(var P: TestPage "PAG OMm RngNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_RngNav(var P: TestPage "PAG OMm RngNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_RngNav(var P: TestPage "PAG OMm RngNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_RngNav(var P: TestPage "PAG OMm RngNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_RngNav(var P: TestPage "PAG OMm RngNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_RngNav(var P: TestPage "PAG OMm RngNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_RngNav(var P: TestPage "PAG OMm RngNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_RngNav(var P: TestPage "PAG OMm RngNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_RngNav(var P: TestPage "PAG OMm RngNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_RngNav(var P: TestPage "PAG OMm RngNav") begin P.OpenView(); end;
    local procedure R_RngNav(var P: TestPage "PAG OMm RngNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_RngNav(P) then E('pe'); if not Tcap_RngNav(P) then E('cap'); if not Tno_RngNav(P) then E('no'); if not Tname_RngNav(P) then E('name'); if not TnoteV_RngNav(P) then E('noteV'); if not TnameE_RngNav(P) then E('nameE'); 
    end;
    local procedure W_RngNav(var P: TestPage "PAG OMm RngNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_RngNav(P) then E('set') else S('set', 'ok'); if not TClose_RngNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_RngNav(var Pg: Page "PAG OMm RngNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_RngNav(var Pg: Page "PAG OMm RngNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_RngNav(var P: TestPage "PAG OMm RngNav")
    begin
        S('h', 'HM'); R_RngNav(P); if not TSet_RngNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_RngNav(var P: TestPage "PAG OMm RngNav")
    begin
        S('h', 'HP'); R_RngNav(P); if not TSet_RngNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FindDlg(var P: TestPage "PAG OMm FindDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FindDlg(var P: TestPage "PAG OMm FindDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_FindDlg(var P: TestPage "PAG OMm FindDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_FindDlg(var P: TestPage "PAG OMm FindDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FindDlg(var P: TestPage "PAG OMm FindDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FindDlg(var P: TestPage "PAG OMm FindDlg") begin P.OpenView(); end;
    local procedure R_FindDlg(var P: TestPage "PAG OMm FindDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_FindDlg(P) then E('pe'); if not Tcap_FindDlg(P) then E('cap'); if not Tno_FindDlg(P) then E('no'); if not Tname_FindDlg(P) then E('name'); if not TnoteV_FindDlg(P) then E('noteV'); if not TnameE_FindDlg(P) then E('nameE'); S('find', Cnt.GetFind()); 
    end;
    local procedure W_FindDlg(var P: TestPage "PAG OMm FindDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FindDlg(P) then E('set') else S('set', 'ok'); if not TClose_FindDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_FindDlg(var Pg: Page "PAG OMm FindDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FindDlg(var Pg: Page "PAG OMm FindDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_FindDlg(var P: TestPage "PAG OMm FindDlg")
    begin
        S('h', 'HM'); R_FindDlg(P); if not TSet_FindDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_FindDlg(var P: TestPage "PAG OMm FindDlg")
    begin
        S('h', 'HP'); R_FindDlg(P); if not TSet_FindDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_FindDlg(var L: TestPage "PAG OMm Launch") begin L.AN_FindDlg.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_FindDlg(var L: TestPage "PAG OMm Launch") begin L.AL_FindDlg.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_FindDlg(var L: TestPage "PAG OMm Launch") begin L.AV_FindDlg.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_FindDlg(var L: TestPage "PAG OMm Launch") begin L.AC_FindDlg.Invoke(); end;
    [TryFunction] local procedure Tpe_FindNav(var P: TestPage "PAG OMm FindNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FindNav(var P: TestPage "PAG OMm FindNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FindNav(var P: TestPage "PAG OMm FindNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FindNav(var P: TestPage "PAG OMm FindNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_FindNav(var P: TestPage "PAG OMm FindNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_FindNav(var P: TestPage "PAG OMm FindNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_FindNav(var P: TestPage "PAG OMm FindNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_FindNav(var P: TestPage "PAG OMm FindNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_FindNav(var P: TestPage "PAG OMm FindNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_FindNav(var P: TestPage "PAG OMm FindNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_FindNav(var P: TestPage "PAG OMm FindNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_FindNav(var P: TestPage "PAG OMm FindNav") begin P.OpenView(); end;
    local procedure R_FindNav(var P: TestPage "PAG OMm FindNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_FindNav(P) then E('pe'); if not Tcap_FindNav(P) then E('cap'); if not Tno_FindNav(P) then E('no'); if not Tname_FindNav(P) then E('name'); if not TnoteV_FindNav(P) then E('noteV'); if not TnameE_FindNav(P) then E('nameE'); S('find', Cnt.GetFind()); 
    end;
    local procedure W_FindNav(var P: TestPage "PAG OMm FindNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_FindNav(P) then E('set') else S('set', 'ok'); if not TClose_FindNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_FindNav(var Pg: Page "PAG OMm FindNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_FindNav(var Pg: Page "PAG OMm FindNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_FindNav(var P: TestPage "PAG OMm FindNav")
    begin
        S('h', 'HM'); R_FindNav(P); if not TSet_FindNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_FindNav(var P: TestPage "PAG OMm FindNav")
    begin
        S('h', 'HP'); R_FindNav(P); if not TSet_FindNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure TryAct_AN_FindNav(var L: TestPage "PAG OMm Launch") begin L.AN_FindNav.Invoke(); end;
    [TryFunction] local procedure TryAct_AL_FindNav(var L: TestPage "PAG OMm Launch") begin L.AL_FindNav.Invoke(); end;
    [TryFunction] local procedure TryAct_AV_FindNav(var L: TestPage "PAG OMm Launch") begin L.AV_FindNav.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_FindNav(var L: TestPage "PAG OMm Launch") begin L.AC_FindNav.Invoke(); end;
    [TryFunction] local procedure Tpe_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DcfDlg(var P: TestPage "PAG OMm DcfDlg") begin P.OpenView(); end;
    local procedure R_DcfDlg(var P: TestPage "PAG OMm DcfDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DcfDlg(P) then E('pe'); if not Tcap_DcfDlg(P) then E('cap'); if not Tno_DcfDlg(P) then E('no'); if not Tname_DcfDlg(P) then E('name'); if not TnoteV_DcfDlg(P) then E('noteV'); if not TnameE_DcfDlg(P) then E('nameE'); 
    end;
    local procedure W_DcfDlg(var P: TestPage "PAG OMm DcfDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DcfDlg(P) then E('set') else S('set', 'ok'); if not TClose_DcfDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DcfDlg(var Pg: Page "PAG OMm DcfDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DcfDlg(var Pg: Page "PAG OMm DcfDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DcfDlg(var P: TestPage "PAG OMm DcfDlg")
    begin
        S('h', 'HM'); R_DcfDlg(P); if not TSet_DcfDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DcfDlg(var P: TestPage "PAG OMm DcfDlg")
    begin
        S('h', 'HP'); R_DcfDlg(P); if not TSet_DcfDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DcfNav(var P: TestPage "PAG OMm DcfNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DcfNav(var P: TestPage "PAG OMm DcfNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_DcfNav(var P: TestPage "PAG OMm DcfNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DcfNav(var P: TestPage "PAG OMm DcfNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DcfNav(var P: TestPage "PAG OMm DcfNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DcfNav(var P: TestPage "PAG OMm DcfNav") begin P.OpenView(); end;
    local procedure R_DcfNav(var P: TestPage "PAG OMm DcfNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DcfNav(P) then E('pe'); if not Tcap_DcfNav(P) then E('cap'); if not Tno_DcfNav(P) then E('no'); if not Tname_DcfNav(P) then E('name'); if not TnoteV_DcfNav(P) then E('noteV'); if not TnameE_DcfNav(P) then E('nameE'); 
    end;
    local procedure W_DcfNav(var P: TestPage "PAG OMm DcfNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DcfNav(P) then E('set') else S('set', 'ok'); if not TClose_DcfNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DcfNav(var Pg: Page "PAG OMm DcfNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DcfNav(var Pg: Page "PAG OMm DcfNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DcfNav(var P: TestPage "PAG OMm DcfNav")
    begin
        S('h', 'HM'); R_DcfNav(P); if not TSet_DcfNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DcfNav(var P: TestPage "PAG OMm DcfNav")
    begin
        S('h', 'HP'); R_DcfNav(P); if not TSet_DcfNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DceDlg(var P: TestPage "PAG OMm DceDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DceDlg(var P: TestPage "PAG OMm DceDlg") begin P.Close(); end;
    [TryFunction] local procedure TNext_DceDlg(var P: TestPage "PAG OMm DceDlg") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DceDlg(var P: TestPage "PAG OMm DceDlg") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DceDlg(var P: TestPage "PAG OMm DceDlg") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DceDlg(var P: TestPage "PAG OMm DceDlg") begin P.OpenView(); end;
    local procedure R_DceDlg(var P: TestPage "PAG OMm DceDlg")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DceDlg(P) then E('pe'); if not Tcap_DceDlg(P) then E('cap'); if not Tno_DceDlg(P) then E('no'); if not Tname_DceDlg(P) then E('name'); if not TnoteV_DceDlg(P) then E('noteV'); if not TnameE_DceDlg(P) then E('nameE'); 
    end;
    local procedure W_DceDlg(var P: TestPage "PAG OMm DceDlg")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DceDlg(P) then E('set') else S('set', 'ok'); if not TClose_DceDlg(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DceDlg(var Pg: Page "PAG OMm DceDlg") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DceDlg(var Pg: Page "PAG OMm DceDlg") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DceDlg(var P: TestPage "PAG OMm DceDlg")
    begin
        S('h', 'HM'); R_DceDlg(P); if not TSet_DceDlg(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DceDlg(var P: TestPage "PAG OMm DceDlg")
    begin
        S('h', 'HP'); R_DceDlg(P); if not TSet_DceDlg(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_DceNav(var P: TestPage "PAG OMm DceNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DceNav(var P: TestPage "PAG OMm DceNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DceNav(var P: TestPage "PAG OMm DceNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DceNav(var P: TestPage "PAG OMm DceNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DceNav(var P: TestPage "PAG OMm DceNav") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DceNav(var P: TestPage "PAG OMm DceNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DceNav(var P: TestPage "PAG OMm DceNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DceNav(var P: TestPage "PAG OMm DceNav") begin P.Close(); end;
    [TryFunction] local procedure TNext_DceNav(var P: TestPage "PAG OMm DceNav") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DceNav(var P: TestPage "PAG OMm DceNav") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DceNav(var P: TestPage "PAG OMm DceNav") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DceNav(var P: TestPage "PAG OMm DceNav") begin P.OpenView(); end;
    local procedure R_DceNav(var P: TestPage "PAG OMm DceNav")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DceNav(P) then E('pe'); if not Tcap_DceNav(P) then E('cap'); if not Tno_DceNav(P) then E('no'); if not Tname_DceNav(P) then E('name'); if not TnoteV_DceNav(P) then E('noteV'); if not TnameE_DceNav(P) then E('nameE'); 
    end;
    local procedure W_DceNav(var P: TestPage "PAG OMm DceNav")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DceNav(P) then E('set') else S('set', 'ok'); if not TClose_DceNav(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DceNav(var Pg: Page "PAG OMm DceNav") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DceNav(var Pg: Page "PAG OMm DceNav") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DceNav(var P: TestPage "PAG OMm DceNav")
    begin
        S('h', 'HM'); R_DceNav(P); if not TSet_DceNav(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DceNav(var P: TestPage "PAG OMm DceNav")
    begin
        S('h', 'HP'); R_DceNav(P); if not TSet_DceNav(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin P.Close(); end;
    [TryFunction] local procedure TNext_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap") begin P.OpenView(); end;
    local procedure R_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DcfNoCap(P) then E('pe'); if not Tcap_DcfNoCap(P) then E('cap'); if not Tno_DcfNoCap(P) then E('no'); if not Tname_DcfNoCap(P) then E('name'); if not TnoteV_DcfNoCap(P) then E('noteV'); if not TnameE_DcfNoCap(P) then E('nameE'); 
    end;
    local procedure W_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DcfNoCap(P) then E('set') else S('set', 'ok'); if not TClose_DcfNoCap(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DcfNoCap(var Pg: Page "PAG OMm DcfNoCap") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DcfNoCap(var Pg: Page "PAG OMm DcfNoCap") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap")
    begin
        S('h', 'HM'); R_DcfNoCap(P); if not TSet_DcfNoCap(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap")
    begin
        S('h', 'HP'); R_DcfNoCap(P); if not TSet_DcfNoCap(P) then E('set') else S('set', 'ok');
    end;
    [TryFunction] local procedure Tpe_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnoteV_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('note', P.NoteF.Value()); end;
    [TryFunction] local procedure TnameE_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure TSet_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure TClose_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin P.Close(); end;
    [TryFunction] local procedure TNext_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin S('next', P.Next()); end;
    [TryFunction] local procedure TOpenNew_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin P.OpenNew(); end;
    [TryFunction] local procedure TOpenEdit_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin P.OpenEdit(); end;
    [TryFunction] local procedure TOpenView_DceNoCap(var P: TestPage "PAG OMm DceNoCap") begin P.OpenView(); end;
    local procedure R_DceNoCap(var P: TestPage "PAG OMm DceNoCap")
    begin
        S('last', GetLastErrorText()); S('n0', Cnt.Get()); if not Tpe_DceNoCap(P) then E('pe'); if not Tcap_DceNoCap(P) then E('cap'); if not Tno_DceNoCap(P) then E('no'); if not Tname_DceNoCap(P) then E('name'); if not TnoteV_DceNoCap(P) then E('noteV'); if not TnameE_DceNoCap(P) then E('nameE'); 
    end;
    local procedure W_DceNoCap(var P: TestPage "PAG OMm DceNoCap")
    var Row: Record "PAG OMs Row";
    begin
        if not TSet_DceNoCap(P) then E('set') else S('set', 'ok'); if not TClose_DceNoCap(P) then E('close');
        S('rows', Row.Count()); if Row.Get('R1') then S('r1', Row.Name); if Row.Get('') then S('blank', Row.Name);
    end;
    [TryFunction] local procedure TryRun_DceNoCap(var Pg: Page "PAG OMm DceNoCap") begin Pg.Run(); end;
    [TryFunction] local procedure TryModal_DceNoCap(var Pg: Page "PAG OMm DceNoCap") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure HM_DceNoCap(var P: TestPage "PAG OMm DceNoCap")
    begin
        S('h', 'HM'); R_DceNoCap(P); if not TSet_DceNoCap(P) then E('set') else S('set', 'ok');
    end;
    [PageHandler] procedure HP_DceNoCap(var P: TestPage "PAG OMm DceNoCap")
    begin
        S('h', 'HP'); R_DceNoCap(P); if not TSet_DceNoCap(P) then E('set') else S('set', 'ok');
    end;
    local procedure Nx_DcfDlg(var P: TestPage "PAG OMm DcfDlg")
    begin
        if not TNext_DcfDlg(P) then E('next'); if not Tcap_DcfDlg(P) then E('cap2'); if not Tno_DcfDlg(P) then E('no2');
    end;
    local procedure Nx_DcfNav(var P: TestPage "PAG OMm DcfNav")
    begin
        if not TNext_DcfNav(P) then E('next'); if not Tcap_DcfNav(P) then E('cap2'); if not Tno_DcfNav(P) then E('no2');
    end;
    local procedure Nx_DceDlg(var P: TestPage "PAG OMm DceDlg")
    begin
        if not TNext_DceDlg(P) then E('next'); if not Tcap_DceDlg(P) then E('cap2'); if not Tno_DceDlg(P) then E('no2');
    end;
    local procedure Nx_DceNav(var P: TestPage "PAG OMm DceNav")
    begin
        if not TNext_DceNav(P) then E('next'); if not Tcap_DceNav(P) then E('cap2'); if not Tno_DceNav(P) then E('no2');
    end;
    local procedure Nx_DcfNoCap(var P: TestPage "PAG OMm DcfNoCap")
    begin
        if not TNext_DcfNoCap(P) then E('next'); if not Tcap_DcfNoCap(P) then E('cap2'); if not Tno_DcfNoCap(P) then E('no2');
    end;
    local procedure Nx_DceNoCap(var P: TestPage "PAG OMm DceNoCap")
    begin
        if not TNext_DceNoCap(P) then E('next'); if not Tcap_DceNoCap(P) then E('cap2'); if not Tno_DceNoCap(P) then E('no2');
    end;
    [TryFunction] local procedure TryAct_AC_NavErrE(var L: TestPage "PAG OMm Launch") begin L.AC_NavErrE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavErrS(var L: TestPage "PAG OMm Launch") begin L.AC_NavErrS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavTfE(var L: TestPage "PAG OMm Launch") begin L.AC_NavTfE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavTfS(var L: TestPage "PAG OMm Launch") begin L.AC_NavTfS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavGetE(var L: TestPage "PAG OMm Launch") begin L.AC_NavGetE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavGetS(var L: TestPage "PAG OMm Launch") begin L.AC_NavGetS.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavDivE(var L: TestPage "PAG OMm Launch") begin L.AC_NavDivE.Invoke(); end;
    [TryFunction] local procedure TryAct_AC_NavDivS(var L: TestPage "PAG OMm Launch") begin L.AC_NavDivS.Invoke(); end;
}
codeunit 76672 "PAG OMm Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm DlgErrS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubDlgErrS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Error('boom'); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm DlgTfS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubDlgTfS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Rec.TestField(Name); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm DlgGetS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubDlgGetS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Other.Get('NOPE'); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm DlgDivS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubDlgDivS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Zero := 0; Zero := 1 div Zero; end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm NavErrS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubNavErrS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Error('boom'); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm NavTfS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubNavTfS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Rec.TestField(Name); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm NavGetS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubNavGetS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Other.Get('NOPE'); end;
    [EventSubscriber(ObjectType::Page, Page::"PAG OMm NavDivS", 'OnNewRecordEvent', '', false, false)]
    local procedure SubNavDivS(var Rec: Record "PAG OMs Row"; BelowxRec: Boolean; var xRec: Record "PAG OMs Row") var Other: Record "PAG OMs Row"; Zero: Integer; begin Zero := 0; Zero := 1 div Zero; end;
}
