// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-provider-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); self-contained tables, log, part pages, host pages and page extensions 65230..65256
// A Provider part that loaded no row: rows stored behind it, writes on the linked part, stored blank values, host page types.
// BC versions: 27, 28, 29

// local object: the tables, part pages and host pages are the fixtures under test (their areas, Provider and page extensions).
// singleinstance-shared-on-purpose: "OBJ PLR Log" is read by the pages of this file; every test calls Seed, which resets it.
table 65235 "OBJ PLR Head" { fields { field(1; "No."; Code[10]) { } } keys { key(PK; "No.") { } }
    trigger OnInsert() var L: Codeunit "OBJ PLR Log"; begin L.Add('t-ins(' + "No." + ')'); end; }

table 65236 "OBJ PLR Line" { fields { field(1; "Doc No."; Code[10]) { } field(2; "Line No."; Integer) { } field(3; "Line Code"; Code[10]) { } } keys { key(PK; "Doc No.", "Line No.") { } } }

table 65237 "OBJ PLR Detail" { fields { field(1; "Entry No."; Integer) { } field(2; "Line Ref"; Integer) { } field(3; "Code Ref"; Code[10]) { } field(4; Kind; Option) { OptionMembers = A,B,C; } field(5; Info; Text[30]) { } } keys { key(PK; "Entry No.") { } } }

codeunit 65233 "OBJ PLR Log" { SingleInstance = true; var E: Text; O: Text;
 procedure Reset() begin E := ''; O := ''; end; procedure Add(V: Text) begin E += V + ' | '; end; procedure Dump(): Text var R: Text; begin R := E; E := ''; exit(R); end;
 procedure SetObs(V: Text) begin O := V; end; procedure Obs(): Text begin exit(O); end; }

page 65234 "OBJ PLR LinesRO" { PageType = ListPart; SourceTable = "OBJ PLR Line"; Editable = false;
    layout { area(Content) { repeater(R) { field(LineNo; Rec."Line No.") { ApplicationArea = All; } field(LineCode; Rec."Line Code") { ApplicationArea = All; } } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('lr(' + Format(Rec."Line No.") + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('l-ins(' + Rec."Doc No." + ',' + Format(Rec."Line No.") + ')'); exit(true); end;
    trigger OnNewRecord(B: Boolean) var L: Codeunit "OBJ PLR Log"; begin L.Add('lnew(' + Format(Rec."Line No.") + ')'); end; }

page 65257 "OBJ PLR LinesRW" { PageType = ListPart; SourceTable = "OBJ PLR Line"; 
    layout { area(Content) { repeater(R) { field(LineNo; Rec."Line No.") { ApplicationArea = All; } field(LineCode; Rec."Line Code") { ApplicationArea = All; } } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('lr(' + Format(Rec."Line No.") + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('l-ins(' + Rec."Doc No." + ',' + Format(Rec."Line No.") + ')'); exit(true); end;
    trigger OnNewRecord(B: Boolean) var L: Codeunit "OBJ PLR Log"; begin L.Add('lnew(' + Format(Rec."Line No.") + ')'); end; }

page 65236 "OBJ PLR DetRO" { PageType = ListPart; SourceTable = "OBJ PLR Detail"; Editable = false;
    layout { area(Content) { repeater(R) { field(Info; Rec.Info) { ApplicationArea = All; } field(LineRef; Rec."Line Ref") { ApplicationArea = All; } } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('dr(' + Rec.Info + ';' + Format(Rec."Line Ref") + ';' + Rec.GetFilters() + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('d-ins(' + Format(Rec."Line Ref") + ')'); exit(true); end;
    trigger OnNewRecord(B: Boolean) var L: Codeunit "OBJ PLR Log"; begin L.Add('dnew(' + Format(Rec."Line Ref") + ';' + Rec.GetFilters() + ')'); end; }

page 65237 "OBJ PLR DetRW" { PageType = ListPart; SourceTable = "OBJ PLR Detail"; 
    layout { area(Content) { repeater(R) { field(Info; Rec.Info) { ApplicationArea = All; } field(LineRef; Rec."Line Ref") { ApplicationArea = All; } } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('dr(' + Rec.Info + ';' + Format(Rec."Line Ref") + ';' + Rec.GetFilters() + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('d-ins(' + Format(Rec."Line Ref") + ')'); exit(true); end;
    trigger OnNewRecord(B: Boolean) var L: Codeunit "OBJ PLR Log"; begin L.Add('dnew(' + Format(Rec."Line Ref") + ';' + Rec.GetFilters() + ')'); end; }

page 65238 "OBJ PLR LinesCP" { PageType = CardPart; SourceTable = "OBJ PLR Line"; Editable = false;
    layout { area(Content) { field(LineNo; Rec."Line No.") { ApplicationArea = All; } field(LineCode; Rec."Line Code") { ApplicationArea = All; } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('lr(' + Format(Rec."Line No.") + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('l-ins(' + Rec."Doc No." + ',' + Format(Rec."Line No.") + ')'); exit(true); end;
    trigger OnNewRecord(B: Boolean) var L: Codeunit "OBJ PLR Log"; begin L.Add('lnew(' + Format(Rec."Line No.") + ')'); end; }

page 65239 "OBJ PLR CardFBRORO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65240 "OBJ PLR CardCTRWRO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65241 "OBJ PLR CardXCRWRO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65241 "OBJ PLR CardXCRWRO X" extends "OBJ PLR CardXCRWRO" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65242 "OBJ PLR CardXCRORO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65242 "OBJ PLR CardXCRORO X" extends "OBJ PLR CardXCRORO" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65243 "OBJ PLR CardBFRORO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) {  } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65243 "OBJ PLR CardBFRORO X" extends "OBJ PLR CardBFRORO" { layout { addlast(FactBoxes) { part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65244 "OBJ PLR CardFBRORW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65245 "OBJ PLR CardFBRWRW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65246 "OBJ PLR CardCTRORW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65247 "OBJ PLR CardCFRORO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } } area(FactBoxes) { part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65248 "OBJ PLR CardXCRORW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65248 "OBJ PLR CardXCRORW X" extends "OBJ PLR CardXCRORW" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65249 "OBJ PLR CardXCRWRW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65249 "OBJ PLR CardXCRWRW X" extends "OBJ PLR CardXCRWRW" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65250 "OBJ PLR CardBFRWRW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) {  } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65250 "OBJ PLR CardBFRWRW X" extends "OBJ PLR CardBFRWRW" { layout { addlast(FactBoxes) { part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65251 "OBJ PLR CardBXRWRW" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65251 "OBJ PLR CardBXRWRW X" extends "OBJ PLR CardBXRWRW" { layout { addlast(Content) { part(Lines; "OBJ PLR LinesRW") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRW") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65252 "OBJ PLR CardOneRORO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65253 "OBJ PLR CardOneCPRO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesCP") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65254 "OBJ PLR DocFBRORO" { PageType = Document; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65255 "OBJ PLR DocXCRORO" { PageType = Document; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65255 "OBJ PLR DocXCRORO X" extends "OBJ PLR DocXCRORO" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65256 "OBJ PLR LPXCRORO" { PageType = ListPlus; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } part(Lines; "OBJ PLR LinesRO") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); } }  }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

pageextension 65256 "OBJ PLR LPXCRORO X" extends "OBJ PLR LPXCRORO" { layout { addlast(Content) { part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } } }

page 65258 "OBJ PLR CardFBCPRO" { PageType = Card; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesCP") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65259 "OBJ PLR DocFBCPRO" { PageType = Document; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesCP") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }

page 65277 "OBJ PLR LPFBCPRO" { PageType = ListPlus; SourceTable = "OBJ PLR Head";
    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; }  } area(FactBoxes) { part(Lines; "OBJ PLR LinesCP") { ApplicationArea = All; SubPageLink = "Doc No." = field("No."); }part(Detail; "OBJ PLR DetRO") { ApplicationArea = All; Provider = Lines; SubPageLink = "Line Ref" = field("Line No."); } } }
    trigger OnAfterGetCurrRecord() var L: Codeunit "OBJ PLR Log"; begin L.Add('host-row(' + Rec."No." + ')'); end;
    trigger OnInsertRecord(B: Boolean): Boolean var L: Codeunit "OBJ PLR Log"; begin L.Add('h-insrec(' + Rec."No." + ')'); exit(true); end; }
