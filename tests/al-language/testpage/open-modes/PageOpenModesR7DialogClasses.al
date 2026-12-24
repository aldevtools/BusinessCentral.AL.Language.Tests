// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): the error class of OnNewRecord by route: more error classes, the Page.Run handler and edit action routes, NavigatePage and ConfirmationDialog. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77402 "P7A Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77403 "P7A Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
codeunit 77404 "P7 Fail" { trigger OnRun() begin Error('boom run'); end;
 [TryFunction] procedure TryBoom() begin Error('boom try'); end; }
page 77400 "P7 AFF"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AFF';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other.SetRange("No.", 'NOPE'); Other.FindFirst(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77401 "P7 AFS"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AFS';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other.SetRange("No.", 'NOPE'); Other.FindSet(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77402 "P7 AFL"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AFL';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other.SetRange("No.", 'NOPE'); Other.FindLast(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77403 "P7 AMod"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AMod';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other."No." := 'NOPE'; Other.Modify(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77404 "P7 ADel"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ADel';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other."No." := 'NOPE'; Other.Delete(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77405 "P7 ARen"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ARen';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other."No." := 'NOPE'; Other.Rename('NOPE2'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77406 "P7 AOvC"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AOvC';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); T := 'ABCDEFGHIJKLMNO'; C10 := T; end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77407 "P7 AList"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AList';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); I := L.Get(5); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77408 "P7 ADict"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ADict';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); I := D.Get(5); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77409 "P7 AConv"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AConv';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); V := 'abc'; I := V; end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77410 "P7 ACRun"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ACRun';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Codeunit.Run(Codeunit::"P7 Fail"); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77414 "P7 ATry"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ATry';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Fail.TryBoom(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77416 "P7 AJson"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AJson';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); JO.ReadFrom('{bad'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77418 "P7 AXmlE"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AXmlE';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); XmlDocument.ReadFrom('<a', XD); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77419 "P7 AFerr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AFerr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.FieldError(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77420 "P7 AIns"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AIns';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77421 "P7 AInsRead"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AInsRead';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); Other.Reset(); if Other.FindFirst() then; end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77422 "P7 AEval"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AEval';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Evaluate(I, 'abc'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77423 "P7 AOvf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AOvf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); I := 2147483647; I := I + 1; end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77424 "P7 AArr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AArr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); I := 5; Arr[I] := 1; end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77425 "P7 AVal"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AVal';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rel.Validate(Ref, 'NOPE'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77426 "P7 AErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77427 "P7 ATf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ATf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77428 "P7 NavErr"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap NavErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77429 "P7 NavTf"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap NavTf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77430 "P7 NavFerr"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap NavFerr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.FieldError(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77431 "P7 CnfErr"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap CnfErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77432 "P7 CnfTf"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap CnfTf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77433 "P7 CnfFerr"
{
    PageType = ConfirmationDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap CnfFerr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; L: List of [Integer]; D: Dictionary of [Integer, Integer]; V: Variant; C10: Code[10]; T: Text; JO: JsonObject; JV: JsonValue; XD: XmlDocument; Fail: Codeunit "P7 Fail"; begin Cnt.Add(); Rec.FieldError(Name); end;
    var Cnt: Codeunit "P7A Count"; 
}
page 77434 "P7 Launch" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoAFF) { ApplicationArea = All; RunObject = page "P7 AFF"; RunPageMode = Create; } action(GoAFS) { ApplicationArea = All; RunObject = page "P7 AFS"; RunPageMode = Create; } action(GoAFL) { ApplicationArea = All; RunObject = page "P7 AFL"; RunPageMode = Create; } action(GoAMod) { ApplicationArea = All; RunObject = page "P7 AMod"; RunPageMode = Create; } action(GoADel) { ApplicationArea = All; RunObject = page "P7 ADel"; RunPageMode = Create; } action(GoARen) { ApplicationArea = All; RunObject = page "P7 ARen"; RunPageMode = Create; } action(GoAOvC) { ApplicationArea = All; RunObject = page "P7 AOvC"; RunPageMode = Create; } action(GoAList) { ApplicationArea = All; RunObject = page "P7 AList"; RunPageMode = Create; } action(GoADict) { ApplicationArea = All; RunObject = page "P7 ADict"; RunPageMode = Create; } action(GoAConv) { ApplicationArea = All; RunObject = page "P7 AConv"; RunPageMode = Create; } action(GoACRun) { ApplicationArea = All; RunObject = page "P7 ACRun"; RunPageMode = Create; } action(GoATry) { ApplicationArea = All; RunObject = page "P7 ATry"; RunPageMode = Create; } action(GoAJson) { ApplicationArea = All; RunObject = page "P7 AJson"; RunPageMode = Create; } action(GoAXmlE) { ApplicationArea = All; RunObject = page "P7 AXmlE"; RunPageMode = Create; } action(GoAFerr) { ApplicationArea = All; RunObject = page "P7 AFerr"; RunPageMode = Create; } action(GoAIns) { ApplicationArea = All; RunObject = page "P7 AIns"; RunPageMode = Create; } action(GoAInsRead) { ApplicationArea = All; RunObject = page "P7 AInsRead"; RunPageMode = Create; } action(GoAEval) { ApplicationArea = All; RunObject = page "P7 AEval"; RunPageMode = Create; } action(GoAOvf) { ApplicationArea = All; RunObject = page "P7 AOvf"; RunPageMode = Create; } action(GoAArr) { ApplicationArea = All; RunObject = page "P7 AArr"; RunPageMode = Create; } action(GoAVal) { ApplicationArea = All; RunObject = page "P7 AVal"; RunPageMode = Create; } action(GoAErr) { ApplicationArea = All; RunObject = page "P7 AErr"; RunPageMode = Create; } action(GoATf) { ApplicationArea = All; RunObject = page "P7 ATf"; RunPageMode = Create; } action(EdAFF) { ApplicationArea = All; RunObject = page "P7 AFF"; RunPageMode = Edit; } action(EdAFS) { ApplicationArea = All; RunObject = page "P7 AFS"; RunPageMode = Edit; } action(EdAFL) { ApplicationArea = All; RunObject = page "P7 AFL"; RunPageMode = Edit; } action(EdAMod) { ApplicationArea = All; RunObject = page "P7 AMod"; RunPageMode = Edit; } action(EdADel) { ApplicationArea = All; RunObject = page "P7 ADel"; RunPageMode = Edit; } action(EdARen) { ApplicationArea = All; RunObject = page "P7 ARen"; RunPageMode = Edit; } action(EdAOvC) { ApplicationArea = All; RunObject = page "P7 AOvC"; RunPageMode = Edit; } action(EdAList) { ApplicationArea = All; RunObject = page "P7 AList"; RunPageMode = Edit; } action(EdADict) { ApplicationArea = All; RunObject = page "P7 ADict"; RunPageMode = Edit; } action(EdAConv) { ApplicationArea = All; RunObject = page "P7 AConv"; RunPageMode = Edit; } action(EdACRun) { ApplicationArea = All; RunObject = page "P7 ACRun"; RunPageMode = Edit; } action(EdATry) { ApplicationArea = All; RunObject = page "P7 ATry"; RunPageMode = Edit; } action(EdAJson) { ApplicationArea = All; RunObject = page "P7 AJson"; RunPageMode = Edit; } action(EdAXmlE) { ApplicationArea = All; RunObject = page "P7 AXmlE"; RunPageMode = Edit; } action(EdAFerr) { ApplicationArea = All; RunObject = page "P7 AFerr"; RunPageMode = Edit; } action(EdAIns) { ApplicationArea = All; RunObject = page "P7 AIns"; RunPageMode = Edit; } action(EdAInsRead) { ApplicationArea = All; RunObject = page "P7 AInsRead"; RunPageMode = Edit; } action(EdAEval) { ApplicationArea = All; RunObject = page "P7 AEval"; RunPageMode = Edit; } action(EdAOvf) { ApplicationArea = All; RunObject = page "P7 AOvf"; RunPageMode = Edit; } action(EdAArr) { ApplicationArea = All; RunObject = page "P7 AArr"; RunPageMode = Edit; } action(EdAVal) { ApplicationArea = All; RunObject = page "P7 AVal"; RunPageMode = Edit; } action(EdAErr) { ApplicationArea = All; RunObject = page "P7 AErr"; RunPageMode = Edit; } action(EdATf) { ApplicationArea = All; RunObject = page "P7 ATf"; RunPageMode = Edit; } action(DfAFF) { ApplicationArea = All; RunObject = page "P7 AFF";  } action(DfAFS) { ApplicationArea = All; RunObject = page "P7 AFS";  } action(DfAFL) { ApplicationArea = All; RunObject = page "P7 AFL";  } action(DfAMod) { ApplicationArea = All; RunObject = page "P7 AMod";  } action(DfADel) { ApplicationArea = All; RunObject = page "P7 ADel";  } action(DfARen) { ApplicationArea = All; RunObject = page "P7 ARen";  } action(DfAOvC) { ApplicationArea = All; RunObject = page "P7 AOvC";  } action(DfAList) { ApplicationArea = All; RunObject = page "P7 AList";  } action(DfADict) { ApplicationArea = All; RunObject = page "P7 ADict";  } action(DfAConv) { ApplicationArea = All; RunObject = page "P7 AConv";  } action(DfACRun) { ApplicationArea = All; RunObject = page "P7 ACRun";  } action(DfATry) { ApplicationArea = All; RunObject = page "P7 ATry";  } action(DfAJson) { ApplicationArea = All; RunObject = page "P7 AJson";  } action(DfAXmlE) { ApplicationArea = All; RunObject = page "P7 AXmlE";  } action(DfAFerr) { ApplicationArea = All; RunObject = page "P7 AFerr";  } action(DfAIns) { ApplicationArea = All; RunObject = page "P7 AIns";  } action(DfAInsRead) { ApplicationArea = All; RunObject = page "P7 AInsRead";  } action(DfAEval) { ApplicationArea = All; RunObject = page "P7 AEval";  } action(DfAOvf) { ApplicationArea = All; RunObject = page "P7 AOvf";  } action(DfAArr) { ApplicationArea = All; RunObject = page "P7 AArr";  } action(DfAVal) { ApplicationArea = All; RunObject = page "P7 AVal";  } action(DfAErr) { ApplicationArea = All; RunObject = page "P7 AErr";  } action(DfATf) { ApplicationArea = All; RunObject = page "P7 ATf";  } } } var X: Integer; }
codeunit 77405 "P7 Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P7A Log"; Cnt: Codeunit "P7A Count";
    local procedure Clean()
    var Row: Record "P6 Row"; Typed: Record "P6 Typed"; Aux: Record "P6 Aux"; Rel: Record "P6 Rel";
    begin
        Row.DeleteAll(); Typed.DeleteAll(); Aux.DeleteAll(); Rel.DeleteAll();
        Aux."No." := 'A'; Aux.Insert();
        Commit(); Log.Reset(); Cnt.Reset(); ClearLastError();
    end;
    local procedure Init()
    var Row: Record "P6 Row";
    begin
        Clean(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert(); Row."No." := 'R2'; Row.Name := 'Second'; Row.Insert(); Commit();
    end;
    local procedure InitBlank()
    var Row: Record "P6 Row";
    begin
        Clean(); Row."No." := ''; Row.Name := 'BlankKey'; Row.Insert(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert(); Commit();
    end;
    local procedure S(K: Text; V: Variant) begin Log.S(K, V); end;
    local procedure E(K: Text) begin Log.S(K, '!' + GetLastErrorText()); end;
    local procedure Readers()
    begin
        S('text', GetLastErrorText()); S('textx', Stable(GetLastErrorText(true))); S('code', GetLastErrorCode());
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Seq_EA_AFerr()
    var L: TestPage "P7 Launch";
    begin
        Clean(); L.OpenEdit(); L.EdAFerr.Invoke(); S('ret', 'ok');
        S('text', GetLastErrorText()); S('code', GetLastErrorCode()); S('n1', Cnt.Get()); Host(L);
        L.EdAFerr.Invoke(); S('ret2', 'ok'); S('n2', Cnt.Get()); Host(L); L.Close(); S('closed', 'ok');
        Assert.AreEqual('ret=ok;text=You must specify Name in P6 Row No.=''''.;code=NCLCSRTS:TableErrorStr;n1=1;vec=0;x=0;ret2=ok;n2=2;vec=0;x=0;closed=ok;', Log.Get(), 'Seq_EA_AFerr');
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Seq_EA_AList()
    var L: TestPage "P7 Launch";
    begin
        Clean(); L.OpenEdit(); L.EdAList.Invoke(); S('ret', 'ok');
        S('text', GetLastErrorText()); S('code', GetLastErrorCode()); S('n1', Cnt.Get()); Host(L);
        L.EdAList.Invoke(); S('ret2', 'ok'); S('n2', Cnt.Get()); Host(L); L.Close(); S('closed', 'ok');
        Assert.AreEqual('ret=ok;text=An invalid argument was passed to a ''List'' data type method.;code=ArgumentOutOfRange:TargetInvocation;n1=1;vec=0;x=0;ret2=ok;n2=2;vec=0;x=0;closed=ok;', Log.Get(), 'Seq_EA_AList');
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Seq_EA_AEval()
    var L: TestPage "P7 Launch";
    begin
        Clean(); L.OpenEdit(); L.EdAEval.Invoke(); S('ret', 'ok');
        S('text', GetLastErrorText()); S('code', GetLastErrorCode()); S('n1', Cnt.Get()); Host(L);
        L.EdAEval.Invoke(); S('ret2', 'ok'); S('n2', Cnt.Get()); Host(L); L.Close(); S('closed', 'ok');
        Assert.AreEqual('ret=ok;text=The value "abc" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n1=1;vec=0;x=0;ret2=ok;n2=2;vec=0;x=0;closed=ok;', Log.Get(), 'Seq_EA_AEval');
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Seq_EA_AInsRead()
    var L: TestPage "P7 Launch";
    begin
        Clean(); L.OpenEdit(); L.EdAInsRead.Invoke(); S('ret', 'ok');
        S('text', GetLastErrorText()); S('code', GetLastErrorCode()); S('n1', Cnt.Get()); Host(L);
        L.EdAInsRead.Invoke(); S('ret2', 'ok'); S('n2', Cnt.Get()); Host(L); L.Close(); S('closed', 'ok');
        Assert.AreEqual('ret=ok;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';code=DB:RecordExists;n1=1;vec=0;x=0;ret2=ok;n2=2;vec=0;x=0;closed=ok;', Log.Get(), 'Seq_EA_AInsRead');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Seq_EA_AErr()
    var L: TestPage "P7 Launch";
    begin
        Clean(); L.OpenEdit(); L.EdAErr.Invoke(); S('ret', 'ok');
        S('text', GetLastErrorText()); S('code', GetLastErrorCode()); S('n1', Cnt.Get()); Host(L);
        L.EdAErr.Invoke(); S('ret2', 'ok'); S('n2', Cnt.Get()); Host(L); L.Close(); S('closed', 'ok');
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=ok;text=boom;code=Dialog:TargetInvocation;n1=1;vec=0;x=0;h=M;n0=2;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret2=ok;n2=2;vec=0;x=0;closed=ok;', Log.Get(), 'Seq_EA_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure UnusedHandler_EA_AFerr()
    var L: TestPage "P7 Launch";
    begin
        // the test ends normally: Business Central does not report the handler that never ran
        Clean(); L.OpenEdit(); L.EdAFerr.Invoke();
        Assert.AreEqual(1, Cnt.Get(), 'OnNewRecord runs');
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure UnusedHandler_EA_AList()
    var L: TestPage "P7 Launch";
    begin
        // the test ends normally: Business Central does not report the handler that never ran
        Clean(); L.OpenEdit(); L.EdAList.Invoke();
        Assert.AreEqual(1, Cnt.Get(), 'OnNewRecord runs');
    end;
    local procedure Host(var L: TestPage "P7 Launch") begin S('vec', L.ValidationErrorCount()); S('x', L.X.Value()); end;
    [Test]
    procedure Try_ON_AFF()
    var P: TestPage "P7 AFF";
    begin
        Clean(); if TryCall_Try_ON_AFF(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFF(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AFF');
    end;
    [Test]
    procedure Try_OE_AFF()
    var P: TestPage "P7 AFF";
    begin
        Clean(); if TryCall_Try_OE_AFF(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFF(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AFF');
    end;
    [Test]
    procedure Try_OV_AFF()
    var P: TestPage "P7 AFF";
    begin
        Clean(); if TryCall_Try_OV_AFF(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFF(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AFF');
    end;
    [Test]
    procedure Try_TR_AFF()
    var Pg: Page "P7 AFF"; P: TestPage "P7 AFF";
    begin
        Clean(); if TryCall_Try_TR_AFF(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFF(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AFF');
    end;
    [Test]
    [HandlerFunctions('PH_AFF')]
    procedure Try_PH_AFF()
    var Pg: Page "P7 AFF";
    begin
        Clean(); if TryCall_Try_PH_AFF(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AFF');
    end;
    [Test]
    [HandlerFunctions('H_AFF')]
    procedure Try_EA_AFF()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AFF(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AFF');
    end;
    [Test]
    [HandlerFunctions('H_AFF')]
    procedure Try_AC_AFF()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_AFF(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AFF;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_AFF');
    end;
    [Test]
    [HandlerFunctions('H_AFF')]
    procedure Try_MH_AFF()
    var Pg: Page "P7 AFF";
    begin
        Clean(); if TryCall_Try_MH_AFF(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AFF');
    end;
    [Test]
    procedure Try_ON_AFS()
    var P: TestPage "P7 AFS";
    begin
        Clean(); if TryCall_Try_ON_AFS(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFS(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AFS');
    end;
    [Test]
    procedure Try_OE_AFS()
    var P: TestPage "P7 AFS";
    begin
        Clean(); if TryCall_Try_OE_AFS(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFS(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AFS');
    end;
    [Test]
    procedure Try_OV_AFS()
    var P: TestPage "P7 AFS";
    begin
        Clean(); if TryCall_Try_OV_AFS(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFS(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AFS');
    end;
    [Test]
    procedure Try_TR_AFS()
    var Pg: Page "P7 AFS"; P: TestPage "P7 AFS";
    begin
        Clean(); if TryCall_Try_TR_AFS(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFS(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AFS');
    end;
    [Test]
    [HandlerFunctions('PH_AFS')]
    procedure Try_PH_AFS()
    var Pg: Page "P7 AFS";
    begin
        Clean(); if TryCall_Try_PH_AFS(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AFS');
    end;
    [Test]
    [HandlerFunctions('H_AFS')]
    procedure Try_EA_AFS()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AFS(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AFS');
    end;
    [Test]
    [HandlerFunctions('H_AFS')]
    procedure Try_AC_AFS()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_AFS(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AFS;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_AFS');
    end;
    [Test]
    [HandlerFunctions('H_AFS')]
    procedure Try_MH_AFS()
    var Pg: Page "P7 AFS";
    begin
        Clean(); if TryCall_Try_MH_AFS(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFS;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AFS');
    end;
    [Test]
    procedure Try_ON_AFL()
    var P: TestPage "P7 AFL";
    begin
        Clean(); if TryCall_Try_ON_AFL(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFL(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AFL');
    end;
    [Test]
    procedure Try_OE_AFL()
    var P: TestPage "P7 AFL";
    begin
        Clean(); if TryCall_Try_OE_AFL(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFL(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AFL');
    end;
    [Test]
    procedure Try_OV_AFL()
    var P: TestPage "P7 AFL";
    begin
        Clean(); if TryCall_Try_OV_AFL(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFL(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AFL');
    end;
    [Test]
    procedure Try_TR_AFL()
    var Pg: Page "P7 AFL"; P: TestPage "P7 AFL";
    begin
        Clean(); if TryCall_Try_TR_AFL(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFL(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AFL');
    end;
    [Test]
    [HandlerFunctions('PH_AFL')]
    procedure Try_PH_AFL()
    var Pg: Page "P7 AFL";
    begin
        Clean(); if TryCall_Try_PH_AFL(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AFL');
    end;
    [Test]
    [HandlerFunctions('H_AFL')]
    procedure Try_EA_AFL()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AFL(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AFL');
    end;
    [Test]
    [HandlerFunctions('H_AFL')]
    procedure Try_AC_AFL()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_AFL(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AFL;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_AFL');
    end;
    [Test]
    [HandlerFunctions('H_AFL')]
    procedure Try_MH_AFL()
    var Pg: Page "P7 AFL";
    begin
        Clean(); if TryCall_Try_MH_AFL(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFL;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AFL');
    end;
    [Test]
    procedure Try_ON_AMod()
    var P: TestPage "P7 AMod";
    begin
        Clean(); if TryCall_Try_ON_AMod(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AMod(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AMod');
    end;
    [Test]
    procedure Try_OE_AMod()
    var P: TestPage "P7 AMod";
    begin
        Clean(); if TryCall_Try_OE_AMod(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AMod(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AMod');
    end;
    [Test]
    procedure Try_OV_AMod()
    var P: TestPage "P7 AMod";
    begin
        Clean(); if TryCall_Try_OV_AMod(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AMod(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AMod');
    end;
    [Test]
    procedure Try_TR_AMod()
    var Pg: Page "P7 AMod"; P: TestPage "P7 AMod";
    begin
        Clean(); if TryCall_Try_TR_AMod(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AMod(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AMod');
    end;
    [Test]
    [HandlerFunctions('PH_AMod')]
    procedure Try_PH_AMod()
    var Pg: Page "P7 AMod";
    begin
        Clean(); if TryCall_Try_PH_AMod(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AMod');
    end;
    [Test]
    [HandlerFunctions('H_AMod')]
    procedure Try_EA_AMod()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AMod(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AMod');
    end;
    [Test]
    [HandlerFunctions('H_AMod')]
    procedure Try_AC_AMod()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_AMod(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AMod;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_AMod');
    end;
    [Test]
    [HandlerFunctions('H_AMod')]
    procedure Try_MH_AMod()
    var Pg: Page "P7 AMod";
    begin
        Clean(); if TryCall_Try_MH_AMod(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AMod;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AMod');
    end;
    [Test]
    procedure Try_ON_ADel()
    var P: TestPage "P7 ADel";
    begin
        Clean(); if TryCall_Try_ON_ADel(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADel(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_ADel');
    end;
    [Test]
    procedure Try_OE_ADel()
    var P: TestPage "P7 ADel";
    begin
        Clean(); if TryCall_Try_OE_ADel(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADel(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_ADel');
    end;
    [Test]
    procedure Try_OV_ADel()
    var P: TestPage "P7 ADel";
    begin
        Clean(); if TryCall_Try_OV_ADel(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADel(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_ADel');
    end;
    [Test]
    procedure Try_TR_ADel()
    var Pg: Page "P7 ADel"; P: TestPage "P7 ADel";
    begin
        Clean(); if TryCall_Try_TR_ADel(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADel(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_ADel');
    end;
    [Test]
    [HandlerFunctions('PH_ADel')]
    procedure Try_PH_ADel()
    var Pg: Page "P7 ADel";
    begin
        Clean(); if TryCall_Try_PH_ADel(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_ADel');
    end;
    [Test]
    [HandlerFunctions('H_ADel')]
    procedure Try_EA_ADel()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_ADel(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_ADel');
    end;
    [Test]
    [HandlerFunctions('H_ADel')]
    procedure Try_AC_ADel()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_ADel(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap ADel;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_ADel');
    end;
    [Test]
    [HandlerFunctions('H_ADel')]
    procedure Try_MH_ADel()
    var Pg: Page "P7 ADel";
    begin
        Clean(); if TryCall_Try_MH_ADel(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ADel;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_ADel');
    end;
    [Test]
    procedure Try_ON_ARen()
    var P: TestPage "P7 ARen";
    begin
        Clean(); if TryCall_Try_ON_ARen(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ARen(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_ARen');
    end;
    [Test]
    procedure Try_OE_ARen()
    var P: TestPage "P7 ARen";
    begin
        Clean(); if TryCall_Try_OE_ARen(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ARen(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_ARen');
    end;
    [Test]
    procedure Try_OV_ARen()
    var P: TestPage "P7 ARen";
    begin
        Clean(); if TryCall_Try_OV_ARen(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ARen(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_ARen');
    end;
    [Test]
    procedure Try_TR_ARen()
    var Pg: Page "P7 ARen"; P: TestPage "P7 ARen";
    begin
        Clean(); if TryCall_Try_TR_ARen(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ARen(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_ARen');
    end;
    [Test]
    [HandlerFunctions('PH_ARen')]
    procedure Try_PH_ARen()
    var Pg: Page "P7 ARen";
    begin
        Clean(); if TryCall_Try_PH_ARen(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_ARen');
    end;
    [Test]
    [HandlerFunctions('H_ARen')]
    procedure Try_EA_ARen()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_ARen(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_ARen');
    end;
    [Test]
    [HandlerFunctions('H_ARen')]
    procedure Try_AC_ARen()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_ARen(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap ARen;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_ARen');
    end;
    [Test]
    [HandlerFunctions('H_ARen')]
    procedure Try_MH_ARen()
    var Pg: Page "P7 ARen";
    begin
        Clean(); if TryCall_Try_MH_ARen(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ARen;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_ARen');
    end;
    [Test]
    procedure Try_ON_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); if TryCall_Try_ON_AOvC(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AOvC');
    end;
    [Test]
    procedure Ae_ON_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AOvC');
    end;
    [Test]
    procedure Try_OE_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); if TryCall_Try_OE_AOvC(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AOvC');
    end;
    [Test]
    procedure Ae_OE_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AOvC');
    end;
    [Test]
    procedure Try_OV_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); if TryCall_Try_OV_AOvC(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AOvC');
    end;
    [Test]
    procedure Ae_OV_AOvC()
    var P: TestPage "P7 AOvC";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AOvC');
    end;
    [Test]
    procedure Try_TR_AOvC()
    var Pg: Page "P7 AOvC"; P: TestPage "P7 AOvC";
    begin
        Clean(); if TryCall_Try_TR_AOvC(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AOvC');
    end;
    [Test]
    procedure Ae_TR_AOvC()
    var Pg: Page "P7 AOvC"; P: TestPage "P7 AOvC";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AOvC(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AOvC');
    end;
    [Test]
    [HandlerFunctions('PH_AOvC')]
    procedure Try_PH_AOvC()
    var Pg: Page "P7 AOvC"; P7Used: Page "P7 AOvC";
    begin
        Clean(); if TryCall_Try_PH_AOvC(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AOvC');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AOvC')]
    procedure Ae_PH_AOvC()
    var Pg: Page "P7 AOvC"; P7Used: Page "P7 AOvC";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AOvC');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AOvC')]
    procedure Try_EA_AOvC()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AOvC";
    begin
        Clean(); if TryCall_Try_EA_AOvC(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AOvC');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvC')]
    procedure Try_AC_AOvC()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AOvC";
    begin
        Clean(); if TryCall_Try_AC_AOvC(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:StringLengthExceeded;n=1;', Log.Get(), 'Try_AC_AOvC');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvC')]
    procedure Ae_AC_AOvC()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AOvC";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAOvC.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:StringLengthExceeded;n=1;', Log.Get(), 'Ae_AC_AOvC');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvC')]
    procedure Try_MH_AOvC()
    var Pg: Page "P7 AOvC"; P7Used: Page "P7 AOvC";
    begin
        Clean(); if TryCall_Try_MH_AOvC(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AOvC');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvC')]
    procedure Ae_MH_AOvC()
    var Pg: Page "P7 AOvC"; P7Used: Page "P7 AOvC";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The length of the string is 15, but it must be less than or equal to 10 characters. Value: ABCDEFGHIJKLMNO;textx=The length of the string is 15, but it must be less than or equal to 10 characters. Value: <redacted>;code=StringLengthExceeded:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AOvC');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); if TryCall_Try_ON_AList(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AList');
    end;
    [Test]
    procedure Ae_ON_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AList');
    end;
    [Test]
    procedure Try_OE_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); if TryCall_Try_OE_AList(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AList');
    end;
    [Test]
    procedure Ae_OE_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AList');
    end;
    [Test]
    procedure Try_OV_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); if TryCall_Try_OV_AList(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AList');
    end;
    [Test]
    procedure Ae_OV_AList()
    var P: TestPage "P7 AList";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AList');
    end;
    [Test]
    procedure Try_TR_AList()
    var Pg: Page "P7 AList"; P: TestPage "P7 AList";
    begin
        Clean(); if TryCall_Try_TR_AList(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AList');
    end;
    [Test]
    procedure Ae_TR_AList()
    var Pg: Page "P7 AList"; P: TestPage "P7 AList";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AList(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AList');
    end;
    [Test]
    [HandlerFunctions('PH_AList')]
    procedure Try_PH_AList()
    var Pg: Page "P7 AList"; P7Used: Page "P7 AList";
    begin
        Clean(); if TryCall_Try_PH_AList(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AList');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AList')]
    procedure Ae_PH_AList()
    var Pg: Page "P7 AList"; P7Used: Page "P7 AList";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AList');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Try_EA_AList()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AList";
    begin
        Clean(); if TryCall_Try_EA_AList(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AList');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Try_AC_AList()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AList";
    begin
        Clean(); if TryCall_Try_AC_AList(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:ArgumentOutOfRange;n=1;', Log.Get(), 'Try_AC_AList');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Ae_AC_AList()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AList";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAList.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:ArgumentOutOfRange;n=1;', Log.Get(), 'Ae_AC_AList');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Try_MH_AList()
    var Pg: Page "P7 AList"; P7Used: Page "P7 AList";
    begin
        Clean(); if TryCall_Try_MH_AList(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AList');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AList')]
    procedure Ae_MH_AList()
    var Pg: Page "P7 AList"; P7Used: Page "P7 AList";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=An invalid argument was passed to a ''List'' data type method.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=ArgumentOutOfRange:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AList');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_ON_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); if TryCall_Try_ON_ADict(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_ADict');
    end;
    [Test]
    procedure Ae_ON_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_ADict');
    end;
    [Test]
    procedure Try_OE_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); if TryCall_Try_OE_ADict(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_ADict');
    end;
    [Test]
    procedure Ae_OE_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_ADict');
    end;
    [Test]
    procedure Try_OV_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); if TryCall_Try_OV_ADict(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_ADict');
    end;
    [Test]
    procedure Ae_OV_ADict()
    var P: TestPage "P7 ADict";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_ADict');
    end;
    [Test]
    procedure Try_TR_ADict()
    var Pg: Page "P7 ADict"; P: TestPage "P7 ADict";
    begin
        Clean(); if TryCall_Try_TR_ADict(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_ADict');
    end;
    [Test]
    procedure Ae_TR_ADict()
    var Pg: Page "P7 ADict"; P: TestPage "P7 ADict";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_ADict(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_ADict');
    end;
    [Test]
    [HandlerFunctions('PH_ADict')]
    procedure Try_PH_ADict()
    var Pg: Page "P7 ADict"; P7Used: Page "P7 ADict";
    begin
        Clean(); if TryCall_Try_PH_ADict(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n=1;', Log.Get(), 'Try_PH_ADict');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_ADict')]
    procedure Ae_PH_ADict()
    var Pg: Page "P7 ADict"; P7Used: Page "P7 ADict";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_ADict');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_ADict')]
    procedure Try_EA_ADict()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 ADict";
    begin
        Clean(); if TryCall_Try_EA_ADict(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_ADict');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ADict')]
    procedure Try_AC_ADict()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 ADict";
    begin
        Clean(); if TryCall_Try_AC_ADict(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:KeyNotFound;n=1;', Log.Get(), 'Try_AC_ADict');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ADict')]
    procedure Ae_AC_ADict()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 ADict";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoADict.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:KeyNotFound;n=1;', Log.Get(), 'Ae_AC_ADict');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ADict')]
    procedure Try_MH_ADict()
    var Pg: Page "P7 ADict"; P7Used: Page "P7 ADict";
    begin
        Clean(); if TryCall_Try_MH_ADict(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n=1;', Log.Get(), 'Try_MH_ADict');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ADict')]
    procedure Ae_MH_ADict()
    var Pg: Page "P7 ADict"; P7Used: Page "P7 ADict";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The given key was not present in the dictionary.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=KeyNotFound:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_ADict');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); if TryCall_Try_ON_AConv(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AConv');
    end;
    [Test]
    procedure Ae_ON_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AConv');
    end;
    [Test]
    procedure Try_OE_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); if TryCall_Try_OE_AConv(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AConv');
    end;
    [Test]
    procedure Ae_OE_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AConv');
    end;
    [Test]
    procedure Try_OV_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); if TryCall_Try_OV_AConv(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AConv');
    end;
    [Test]
    procedure Ae_OV_AConv()
    var P: TestPage "P7 AConv";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AConv');
    end;
    [Test]
    procedure Try_TR_AConv()
    var Pg: Page "P7 AConv"; P: TestPage "P7 AConv";
    begin
        Clean(); if TryCall_Try_TR_AConv(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AConv');
    end;
    [Test]
    procedure Ae_TR_AConv()
    var Pg: Page "P7 AConv"; P: TestPage "P7 AConv";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AConv(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AConv');
    end;
    [Test]
    [HandlerFunctions('PH_AConv')]
    procedure Try_PH_AConv()
    var Pg: Page "P7 AConv"; P7Used: Page "P7 AConv";
    begin
        Clean(); if TryCall_Try_PH_AConv(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AConv');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AConv')]
    procedure Ae_PH_AConv()
    var Pg: Page "P7 AConv"; P7Used: Page "P7 AConv";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AConv');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AConv')]
    procedure Try_EA_AConv()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AConv";
    begin
        Clean(); if TryCall_Try_EA_AConv(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AConv');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AConv')]
    procedure Try_AC_AConv()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AConv";
    begin
        Clean(); if TryCall_Try_AC_AConv(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TypeConversion;n=1;', Log.Get(), 'Try_AC_AConv');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AConv')]
    procedure Ae_AC_AConv()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AConv";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAConv.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TypeConversion;n=1;', Log.Get(), 'Ae_AC_AConv');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AConv')]
    procedure Try_MH_AConv()
    var Pg: Page "P7 AConv"; P7Used: Page "P7 AConv";
    begin
        Clean(); if TryCall_Try_MH_AConv(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AConv');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AConv')]
    procedure Ae_MH_AConv()
    var Pg: Page "P7 AConv"; P7Used: Page "P7 AConv";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The expression Variant cannot be type-converted to a Integer value.;textx=The expression Variant cannot be type-converted to a Integer value.;code=TypeConversion:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AConv');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_ON_ACRun()
    var P: TestPage "P7 ACRun";
    begin
        Clean(); if TryCall_Try_ON_ACRun(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ACRun(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_ACRun');
    end;
    [Test]
    procedure Try_OE_ACRun()
    var P: TestPage "P7 ACRun";
    begin
        Clean(); if TryCall_Try_OE_ACRun(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ACRun(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_ACRun');
    end;
    [Test]
    procedure Try_OV_ACRun()
    var P: TestPage "P7 ACRun";
    begin
        Clean(); if TryCall_Try_OV_ACRun(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ACRun(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_ACRun');
    end;
    [Test]
    procedure Try_TR_ACRun()
    var Pg: Page "P7 ACRun"; P: TestPage "P7 ACRun";
    begin
        Clean(); if TryCall_Try_TR_ACRun(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ACRun(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_ACRun');
    end;
    [Test]
    [HandlerFunctions('PH_ACRun')]
    procedure Try_PH_ACRun()
    var Pg: Page "P7 ACRun";
    begin
        Clean(); if TryCall_Try_PH_ACRun(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_ACRun');
    end;
    [Test]
    [HandlerFunctions('H_ACRun')]
    procedure Try_EA_ACRun()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_ACRun(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_ACRun');
    end;
    [Test]
    [HandlerFunctions('H_ACRun')]
    procedure Try_AC_ACRun()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_ACRun(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_ACRun');
    end;
    [Test]
    [HandlerFunctions('H_ACRun')]
    procedure Try_MH_ACRun()
    var Pg: Page "P7 ACRun";
    begin
        Clean(); if TryCall_Try_MH_ACRun(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ACRun;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_ACRun');
    end;
    [Test]
    procedure Try_ON_ATry()
    var P: TestPage "P7 ATry";
    begin
        Clean(); if TryCall_Try_ON_ATry(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ATry(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_ATry');
    end;
    [Test]
    procedure Try_OE_ATry()
    var P: TestPage "P7 ATry";
    begin
        Clean(); if TryCall_Try_OE_ATry(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ATry(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_ATry');
    end;
    [Test]
    procedure Try_OV_ATry()
    var P: TestPage "P7 ATry";
    begin
        Clean(); if TryCall_Try_OV_ATry(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ATry(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_ATry');
    end;
    [Test]
    procedure Try_TR_ATry()
    var Pg: Page "P7 ATry"; P: TestPage "P7 ATry";
    begin
        Clean(); if TryCall_Try_TR_ATry(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ATry(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_ATry');
    end;
    [Test]
    [HandlerFunctions('PH_ATry')]
    procedure Try_PH_ATry()
    var Pg: Page "P7 ATry";
    begin
        Clean(); if TryCall_Try_PH_ATry(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_ATry');
    end;
    [Test]
    [HandlerFunctions('H_ATry')]
    procedure Try_EA_ATry()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_ATry(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_ATry');
    end;
    [Test]
    [HandlerFunctions('H_ATry')]
    procedure Try_AC_ATry()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_AC_ATry(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_ATry');
    end;
    [Test]
    [HandlerFunctions('H_ATry')]
    procedure Try_MH_ATry()
    var Pg: Page "P7 ATry";
    begin
        Clean(); if TryCall_Try_MH_ATry(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ATry;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_ATry');
    end;
    [Test]
    procedure Try_ON_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); if TryCall_Try_ON_AJson(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AJson');
    end;
    [Test]
    procedure Ae_ON_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AJson');
    end;
    [Test]
    procedure Try_OE_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); if TryCall_Try_OE_AJson(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AJson');
    end;
    [Test]
    procedure Ae_OE_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AJson');
    end;
    [Test]
    procedure Try_OV_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); if TryCall_Try_OV_AJson(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AJson');
    end;
    [Test]
    procedure Ae_OV_AJson()
    var P: TestPage "P7 AJson";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AJson');
    end;
    [Test]
    procedure Try_TR_AJson()
    var Pg: Page "P7 AJson"; P: TestPage "P7 AJson";
    begin
        Clean(); if TryCall_Try_TR_AJson(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AJson');
    end;
    [Test]
    procedure Ae_TR_AJson()
    var Pg: Page "P7 AJson"; P: TestPage "P7 AJson";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AJson(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AJson');
    end;
    [Test]
    [HandlerFunctions('PH_AJson')]
    procedure Try_PH_AJson()
    var Pg: Page "P7 AJson"; P7Used: Page "P7 AJson";
    begin
        Clean(); if TryCall_Try_PH_AJson(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AJson');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AJson')]
    procedure Ae_PH_AJson()
    var Pg: Page "P7 AJson"; P7Used: Page "P7 AJson";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AJson');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AJson')]
    procedure Try_EA_AJson()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AJson";
    begin
        Clean(); if TryCall_Try_EA_AJson(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AJson');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AJson')]
    procedure Try_AC_AJson()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AJson";
    begin
        Clean(); if TryCall_Try_AC_AJson(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:InvalidJsonData;n=1;', Log.Get(), 'Try_AC_AJson');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AJson')]
    procedure Ae_AC_AJson()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AJson";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAJson.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:InvalidJsonData;n=1;', Log.Get(), 'Ae_AC_AJson');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AJson')]
    procedure Try_MH_AJson()
    var Pg: Page "P7 AJson"; P7Used: Page "P7 AJson";
    begin
        Clean(); if TryCall_Try_MH_AJson(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AJson');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AJson')]
    procedure Ae_MH_AJson()
    var Pg: Page "P7 AJson"; P7Used: Page "P7 AJson";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The data does not represent a valid JSON token.;textx=The data does not represent a valid JSON token.;code=InvalidJsonData:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AJson');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_ON_AXmlE(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AXmlE');
    end;
    [Test]
    procedure Ae_ON_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AXmlE');
    end;
    [Test]
    procedure Try_OE_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_OE_AXmlE(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AXmlE');
    end;
    [Test]
    procedure Ae_OE_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AXmlE');
    end;
    [Test]
    procedure Try_OV_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_OV_AXmlE(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AXmlE');
    end;
    [Test]
    procedure Ae_OV_AXmlE()
    var P: TestPage "P7 AXmlE";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AXmlE');
    end;
    [Test]
    procedure Try_TR_AXmlE()
    var Pg: Page "P7 AXmlE"; P: TestPage "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_TR_AXmlE(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AXmlE');
    end;
    [Test]
    procedure Ae_TR_AXmlE()
    var Pg: Page "P7 AXmlE"; P: TestPage "P7 AXmlE";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AXmlE(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AXmlE');
    end;
    [Test]
    [HandlerFunctions('PH_AXmlE')]
    procedure Try_PH_AXmlE()
    var Pg: Page "P7 AXmlE"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_PH_AXmlE(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AXmlE');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AXmlE')]
    procedure Ae_PH_AXmlE()
    var Pg: Page "P7 AXmlE"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AXmlE');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AXmlE')]
    procedure Try_EA_AXmlE()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_EA_AXmlE(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AXmlE');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AXmlE')]
    procedure Try_AC_AXmlE()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_AC_AXmlE(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:Xml;n=1;', Log.Get(), 'Try_AC_AXmlE');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AXmlE')]
    procedure Ae_AC_AXmlE()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAXmlE.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:Xml;n=1;', Log.Get(), 'Ae_AC_AXmlE');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AXmlE')]
    procedure Try_MH_AXmlE()
    var Pg: Page "P7 AXmlE"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); if TryCall_Try_MH_AXmlE(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AXmlE');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AXmlE')]
    procedure Ae_MH_AXmlE()
    var Pg: Page "P7 AXmlE"; P7Used: Page "P7 AXmlE";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The following exception was encountered when processing XML data: ''Data at the root level is invalid. Line 1, position 1.'' at line 1 and position 1.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=Xml:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AXmlE');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AFerr')]
    procedure Try_PH_AFerr()
    var Pg: Page "P7 AFerr"; P7Used: Page "P7 AFerr";
    begin
        Clean(); if TryCall_Try_PH_AFerr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Try_PH_AFerr');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AFerr')]
    procedure Ae_PH_AFerr()
    var Pg: Page "P7 AFerr"; P7Used: Page "P7 AFerr";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Ae_PH_AFerr');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Try_EA_AFerr()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AFerr";
    begin
        Clean(); if TryCall_Try_EA_AFerr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AFerr');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AInsRead')]
    procedure Try_PH_AInsRead()
    var Pg: Page "P7 AInsRead"; P7Used: Page "P7 AInsRead";
    begin
        Clean(); if TryCall_Try_PH_AInsRead(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'Try_PH_AInsRead');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AInsRead')]
    procedure Ae_PH_AInsRead()
    var Pg: Page "P7 AInsRead"; P7Used: Page "P7 AInsRead";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'Ae_PH_AInsRead');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Try_EA_AInsRead()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AInsRead";
    begin
        Clean(); if TryCall_Try_EA_AInsRead(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AInsRead');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AEval')]
    procedure Try_PH_AEval()
    var Pg: Page "P7 AEval"; P7Used: Page "P7 AEval";
    begin
        Clean(); if TryCall_Try_PH_AEval(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AEval');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AEval')]
    procedure Ae_PH_AEval()
    var Pg: Page "P7 AEval"; P7Used: Page "P7 AEval";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AEval');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Try_EA_AEval()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AEval";
    begin
        Clean(); if TryCall_Try_EA_AEval(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AEval');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AOvf')]
    procedure Ae_PH_AOvf()
    var Pg: Page "P7 AOvf"; P7Used: Page "P7 AOvf";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AOvf');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure Ae_EA_AOvf()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AOvf";
    begin
        Clean(); L.OpenEdit(); asserterror L.EdAOvf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n=1;', Log.Get(), 'Ae_EA_AOvf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AArr')]
    procedure Try_PH_AArr()
    var Pg: Page "P7 AArr"; P7Used: Page "P7 AArr";
    begin
        Clean(); if TryCall_Try_PH_AArr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'Try_PH_AArr');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('PH_AArr')]
    procedure Ae_PH_AArr()
    var Pg: Page "P7 AArr"; P7Used: Page "P7 AArr";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_AArr');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure Try_EA_AArr()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AArr";
    begin
        Clean(); if TryCall_Try_EA_AArr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EA_AArr');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('PH_AVal')]
    procedure Try_PH_AVal()
    var Pg: Page "P7 AVal";
    begin
        Clean(); if TryCall_Try_PH_AVal(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AVal');
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure Try_EA_AVal()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AVal(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AVal');
    end;
    [Test]
    procedure Try_OE_AErr()
    var P: TestPage "P7 AErr";
    begin
        Clean(); if TryCall_Try_OE_AErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AErr');
    end;
    [Test]
    [HandlerFunctions('PH_AErr')]
    procedure Try_PH_AErr()
    var Pg: Page "P7 AErr";
    begin
        Clean(); if TryCall_Try_PH_AErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=P;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_PH_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Try_EA_AErr()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EA_AErr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EA_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Try_MH_AErr()
    var Pg: Page "P7 AErr";
    begin
        Clean(); if TryCall_Try_MH_AErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AErr');
    end;
    [Test]
    procedure Ae_OE_ATf()
    var P: TestPage "P7 ATf";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_ATf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_ATf');
    end;
    [Test]
    [HandlerFunctions('PH_ATf')]
    procedure Ae_PH_ATf()
    var Pg: Page "P7 ATf"; P7Used: Page "P7 ATf";
    begin
        Clean(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_ATf');
        P7Stored(); P7Used.Run();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Ae_EA_ATf()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 ATf";
    begin
        Clean(); L.OpenEdit(); asserterror L.EdATf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n=1;', Log.Get(), 'Ae_EA_ATf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Try_MH_ATf()
    var Pg: Page "P7 ATf"; P7Used: Page "P7 ATf";
    begin
        Clean(); if TryCall_Try_MH_ATf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Try_MH_ATf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Ae_MH_ATf()
    var Pg: Page "P7 ATf"; P7Used: Page "P7 ATf";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Ae_MH_ATf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Try_EADf_AErr()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EADf_AErr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EADf_AErr');
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Ae_EADf_ATf()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 ATf";
    begin
        Clean(); L.OpenEdit(); asserterror L.DfATf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n=1;', Log.Get(), 'Ae_EADf_ATf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Try_EADf_AFerr()
    var L: TestPage "P7 Launch"; P7Used: Page "P7 AFerr";
    begin
        Clean(); if TryCall_Try_EADf_AFerr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n=1;', Log.Get(), 'Try_EADf_AFerr');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFF')]
    procedure Try_EADf_AFF()
    var L: TestPage "P7 Launch";
    begin
        Clean(); if TryCall_Try_EADf_AFF(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AFF;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_EADf_AFF');
    end;
    [Test]
    procedure Try_OE_NavErr()
    var P: TestPage "P7 NavErr";
    begin
        Clean(); if TryCall_Try_OE_NavErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_NavErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap NavErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_NavErr');
    end;
    [Test]
    [HandlerFunctions('H_NavErr')]
    procedure Try_MH_NavErr()
    var Pg: Page "P7 NavErr";
    begin
        Clean(); if TryCall_Try_MH_NavErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap NavErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_NavErr');
    end;
    [Test]
    procedure Ae_OE_NavTf()
    var P: TestPage "P7 NavTf";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_NavTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_NavTf');
    end;
    [Test]
    [HandlerFunctions('H_NavTf')]
    procedure Try_MH_NavTf()
    var Pg: Page "P7 NavTf"; P7Used: Page "P7 NavTf";
    begin
        Clean(); if TryCall_Try_MH_NavTf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Try_MH_NavTf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_NavTf')]
    procedure Ae_MH_NavTf()
    var Pg: Page "P7 NavTf"; P7Used: Page "P7 NavTf";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Ae_MH_NavTf');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_OE_NavFerr()
    var P: TestPage "P7 NavFerr";
    begin
        Clean(); if TryCall_Try_OE_NavFerr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_NavFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_NavFerr');
    end;
    [Test]
    procedure Ae_OE_NavFerr()
    var P: TestPage "P7 NavFerr";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_NavFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_NavFerr');
    end;
    [Test]
    [HandlerFunctions('H_NavFerr')]
    procedure Try_MH_NavFerr()
    var Pg: Page "P7 NavFerr"; P7Used: Page "P7 NavFerr";
    begin
        Clean(); if TryCall_Try_MH_NavFerr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Try_MH_NavFerr');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_NavFerr')]
    procedure Ae_MH_NavFerr()
    var Pg: Page "P7 NavFerr"; P7Used: Page "P7 NavFerr";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Ae_MH_NavFerr');
        P7Stored(); P7Used.RunModal();
    end;
    [Test]
    procedure Try_OE_CnfErr()
    var P: TestPage "P7 CnfErr";
    begin
        Clean(); if TryCall_Try_OE_CnfErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_CnfErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=0;pe=Yes;cap=Cap CnfErr;no=;name=;nameE=No;n=0;', Log.Get(), 'Try_OE_CnfErr');
    end;
    [Test]
    [HandlerFunctions('H_CnfErr')]
    procedure Try_MH_CnfErr()
    var Pg: Page "P7 CnfErr";
    begin
        Clean(); if TryCall_Try_MH_CnfErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap CnfErr;no=;name=;nameE=No;ret=true;n=0;', Log.Get(), 'Try_MH_CnfErr');
    end;
    [Test]
    procedure Try_OE_CnfTf()
    var P: TestPage "P7 CnfTf";
    begin
        Clean(); if TryCall_Try_OE_CnfTf(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_CnfTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=0;pe=Yes;cap=Cap CnfTf;no=;name=;nameE=No;n=0;', Log.Get(), 'Try_OE_CnfTf');
    end;
    [Test]
    [HandlerFunctions('H_CnfTf')]
    procedure Try_MH_CnfTf()
    var Pg: Page "P7 CnfTf";
    begin
        Clean(); if TryCall_Try_MH_CnfTf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap CnfTf;no=;name=;nameE=No;ret=true;n=0;', Log.Get(), 'Try_MH_CnfTf');
    end;
    [Test]
    procedure Try_OE_CnfFerr()
    var P: TestPage "P7 CnfFerr";
    begin
        Clean(); if TryCall_Try_OE_CnfFerr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_CnfFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=0;pe=Yes;cap=Cap CnfFerr;no=;name=;nameE=No;n=0;', Log.Get(), 'Try_OE_CnfFerr');
    end;
    [Test]
    [HandlerFunctions('H_CnfFerr')]
    procedure Try_MH_CnfFerr()
    var Pg: Page "P7 CnfFerr";
    begin
        Clean(); if TryCall_Try_MH_CnfFerr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap CnfFerr;no=;name=;nameE=No;ret=true;n=0;', Log.Get(), 'Try_MH_CnfFerr');
    end;

    local procedure P7Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    local procedure R_AFF(var P: TestPage "P7 AFF") begin S('n0', Cnt.Get()); if not Tpe_AFF(P) then E('pe'); if not Tcap_AFF(P) then E('cap'); if not Tno_AFF(P) then E('no'); if not Tname_AFF(P) then E('name'); if not TnameE_AFF(P) then E('nameE'); end;
    local procedure R_AFS(var P: TestPage "P7 AFS") begin S('n0', Cnt.Get()); if not Tpe_AFS(P) then E('pe'); if not Tcap_AFS(P) then E('cap'); if not Tno_AFS(P) then E('no'); if not Tname_AFS(P) then E('name'); if not TnameE_AFS(P) then E('nameE'); end;
    local procedure R_AFL(var P: TestPage "P7 AFL") begin S('n0', Cnt.Get()); if not Tpe_AFL(P) then E('pe'); if not Tcap_AFL(P) then E('cap'); if not Tno_AFL(P) then E('no'); if not Tname_AFL(P) then E('name'); if not TnameE_AFL(P) then E('nameE'); end;
    local procedure R_AMod(var P: TestPage "P7 AMod") begin S('n0', Cnt.Get()); if not Tpe_AMod(P) then E('pe'); if not Tcap_AMod(P) then E('cap'); if not Tno_AMod(P) then E('no'); if not Tname_AMod(P) then E('name'); if not TnameE_AMod(P) then E('nameE'); end;
    local procedure R_ADel(var P: TestPage "P7 ADel") begin S('n0', Cnt.Get()); if not Tpe_ADel(P) then E('pe'); if not Tcap_ADel(P) then E('cap'); if not Tno_ADel(P) then E('no'); if not Tname_ADel(P) then E('name'); if not TnameE_ADel(P) then E('nameE'); end;
    local procedure R_ARen(var P: TestPage "P7 ARen") begin S('n0', Cnt.Get()); if not Tpe_ARen(P) then E('pe'); if not Tcap_ARen(P) then E('cap'); if not Tno_ARen(P) then E('no'); if not Tname_ARen(P) then E('name'); if not TnameE_ARen(P) then E('nameE'); end;
    local procedure R_AOvC(var P: TestPage "P7 AOvC") begin S('n0', Cnt.Get()); if not Tpe_AOvC(P) then E('pe'); if not Tcap_AOvC(P) then E('cap'); if not Tno_AOvC(P) then E('no'); if not Tname_AOvC(P) then E('name'); if not TnameE_AOvC(P) then E('nameE'); end;
    local procedure R_AList(var P: TestPage "P7 AList") begin S('n0', Cnt.Get()); if not Tpe_AList(P) then E('pe'); if not Tcap_AList(P) then E('cap'); if not Tno_AList(P) then E('no'); if not Tname_AList(P) then E('name'); if not TnameE_AList(P) then E('nameE'); end;
    local procedure R_ADict(var P: TestPage "P7 ADict") begin S('n0', Cnt.Get()); if not Tpe_ADict(P) then E('pe'); if not Tcap_ADict(P) then E('cap'); if not Tno_ADict(P) then E('no'); if not Tname_ADict(P) then E('name'); if not TnameE_ADict(P) then E('nameE'); end;
    local procedure R_AConv(var P: TestPage "P7 AConv") begin S('n0', Cnt.Get()); if not Tpe_AConv(P) then E('pe'); if not Tcap_AConv(P) then E('cap'); if not Tno_AConv(P) then E('no'); if not Tname_AConv(P) then E('name'); if not TnameE_AConv(P) then E('nameE'); end;
    local procedure R_ACRun(var P: TestPage "P7 ACRun") begin S('n0', Cnt.Get()); if not Tpe_ACRun(P) then E('pe'); if not Tcap_ACRun(P) then E('cap'); if not Tno_ACRun(P) then E('no'); if not Tname_ACRun(P) then E('name'); if not TnameE_ACRun(P) then E('nameE'); end;
    local procedure R_ATry(var P: TestPage "P7 ATry") begin S('n0', Cnt.Get()); if not Tpe_ATry(P) then E('pe'); if not Tcap_ATry(P) then E('cap'); if not Tno_ATry(P) then E('no'); if not Tname_ATry(P) then E('name'); if not TnameE_ATry(P) then E('nameE'); end;
    local procedure R_AJson(var P: TestPage "P7 AJson") begin S('n0', Cnt.Get()); if not Tpe_AJson(P) then E('pe'); if not Tcap_AJson(P) then E('cap'); if not Tno_AJson(P) then E('no'); if not Tname_AJson(P) then E('name'); if not TnameE_AJson(P) then E('nameE'); end;
    local procedure R_AXmlE(var P: TestPage "P7 AXmlE") begin S('n0', Cnt.Get()); if not Tpe_AXmlE(P) then E('pe'); if not Tcap_AXmlE(P) then E('cap'); if not Tno_AXmlE(P) then E('no'); if not Tname_AXmlE(P) then E('name'); if not TnameE_AXmlE(P) then E('nameE'); end;
    local procedure R_AErr(var P: TestPage "P7 AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
    local procedure R_ATf(var P: TestPage "P7 ATf") begin S('n0', Cnt.Get()); if not Tpe_ATf(P) then E('pe'); if not Tcap_ATf(P) then E('cap'); if not Tno_ATf(P) then E('no'); if not Tname_ATf(P) then E('name'); if not TnameE_ATf(P) then E('nameE'); end;
    local procedure R_NavErr(var P: TestPage "P7 NavErr") begin S('n0', Cnt.Get()); if not Tpe_NavErr(P) then E('pe'); if not Tcap_NavErr(P) then E('cap'); if not Tno_NavErr(P) then E('no'); if not Tname_NavErr(P) then E('name'); if not TnameE_NavErr(P) then E('nameE'); end;
    local procedure R_NavTf(var P: TestPage "P7 NavTf") begin S('n0', Cnt.Get()); if not Tpe_NavTf(P) then E('pe'); if not Tcap_NavTf(P) then E('cap'); if not Tno_NavTf(P) then E('no'); if not Tname_NavTf(P) then E('name'); if not TnameE_NavTf(P) then E('nameE'); end;
    local procedure R_NavFerr(var P: TestPage "P7 NavFerr") begin S('n0', Cnt.Get()); if not Tpe_NavFerr(P) then E('pe'); if not Tcap_NavFerr(P) then E('cap'); if not Tno_NavFerr(P) then E('no'); if not Tname_NavFerr(P) then E('name'); if not TnameE_NavFerr(P) then E('nameE'); end;
    local procedure R_CnfErr(var P: TestPage "P7 CnfErr") begin S('n0', Cnt.Get()); if not Tpe_CnfErr(P) then E('pe'); if not Tcap_CnfErr(P) then E('cap'); if not Tno_CnfErr(P) then E('no'); if not Tname_CnfErr(P) then E('name'); if not TnameE_CnfErr(P) then E('nameE'); end;
    local procedure R_CnfTf(var P: TestPage "P7 CnfTf") begin S('n0', Cnt.Get()); if not Tpe_CnfTf(P) then E('pe'); if not Tcap_CnfTf(P) then E('cap'); if not Tno_CnfTf(P) then E('no'); if not Tname_CnfTf(P) then E('name'); if not TnameE_CnfTf(P) then E('nameE'); end;
    local procedure R_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('n0', Cnt.Get()); if not Tpe_CnfFerr(P) then E('pe'); if not Tcap_CnfFerr(P) then E('cap'); if not Tno_CnfFerr(P) then E('no'); if not Tname_CnfFerr(P) then E('name'); if not TnameE_CnfFerr(P) then E('nameE'); end;
    [TryFunction] local procedure TryCall_Try_ON_AFF(var P: TestPage "P7 AFF") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AFF(var P: TestPage "P7 AFF") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AFF(var P: TestPage "P7 AFF") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AFF(var Pg: Page "P7 AFF"; var P: TestPage "P7 AFF") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AFF(var P: TestPage "P7 AFF") begin S('h', 'P'); R_AFF(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AFF(var Pg: Page "P7 AFF") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AFF(var P: TestPage "P7 AFF") begin S('h', 'M'); R_AFF(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AFF(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAFF.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AFF(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAFF.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AFF(var Pg: Page "P7 AFF") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AFS(var P: TestPage "P7 AFS") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AFS(var P: TestPage "P7 AFS") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AFS(var P: TestPage "P7 AFS") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AFS(var Pg: Page "P7 AFS"; var P: TestPage "P7 AFS") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AFS(var P: TestPage "P7 AFS") begin S('h', 'P'); R_AFS(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AFS(var Pg: Page "P7 AFS") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AFS(var P: TestPage "P7 AFS") begin S('h', 'M'); R_AFS(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AFS(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAFS.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AFS(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAFS.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AFS(var Pg: Page "P7 AFS") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AFL(var P: TestPage "P7 AFL") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AFL(var P: TestPage "P7 AFL") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AFL(var P: TestPage "P7 AFL") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AFL(var Pg: Page "P7 AFL"; var P: TestPage "P7 AFL") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AFL(var P: TestPage "P7 AFL") begin S('h', 'P'); R_AFL(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AFL(var Pg: Page "P7 AFL") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AFL(var P: TestPage "P7 AFL") begin S('h', 'M'); R_AFL(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AFL(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAFL.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AFL(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAFL.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AFL(var Pg: Page "P7 AFL") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AMod(var P: TestPage "P7 AMod") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AMod(var P: TestPage "P7 AMod") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AMod(var P: TestPage "P7 AMod") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AMod(var Pg: Page "P7 AMod"; var P: TestPage "P7 AMod") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AMod(var P: TestPage "P7 AMod") begin S('h', 'P'); R_AMod(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AMod(var Pg: Page "P7 AMod") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AMod(var P: TestPage "P7 AMod") begin S('h', 'M'); R_AMod(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AMod(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAMod.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AMod(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAMod.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AMod(var Pg: Page "P7 AMod") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_ADel(var P: TestPage "P7 ADel") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ADel(var P: TestPage "P7 ADel") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ADel(var P: TestPage "P7 ADel") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ADel(var Pg: Page "P7 ADel"; var P: TestPage "P7 ADel") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_ADel(var P: TestPage "P7 ADel") begin S('h', 'P'); R_ADel(P); end;
    [TryFunction] local procedure TryCall_Try_PH_ADel(var Pg: Page "P7 ADel") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_ADel(var P: TestPage "P7 ADel") begin S('h', 'M'); R_ADel(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_ADel(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdADel.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_ADel(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoADel.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_ADel(var Pg: Page "P7 ADel") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_ARen(var P: TestPage "P7 ARen") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ARen(var P: TestPage "P7 ARen") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ARen(var P: TestPage "P7 ARen") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ARen(var Pg: Page "P7 ARen"; var P: TestPage "P7 ARen") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_ARen(var P: TestPage "P7 ARen") begin S('h', 'P'); R_ARen(P); end;
    [TryFunction] local procedure TryCall_Try_PH_ARen(var Pg: Page "P7 ARen") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_ARen(var P: TestPage "P7 ARen") begin S('h', 'M'); R_ARen(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_ARen(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdARen.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_ARen(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoARen.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_ARen(var Pg: Page "P7 ARen") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AOvC(var P: TestPage "P7 AOvC") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AOvC(var P: TestPage "P7 AOvC") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AOvC(var P: TestPage "P7 AOvC") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AOvC(var Pg: Page "P7 AOvC"; var P: TestPage "P7 AOvC") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AOvC(var P: TestPage "P7 AOvC") begin S('h', 'P'); R_AOvC(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AOvC(var Pg: Page "P7 AOvC") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AOvC(var P: TestPage "P7 AOvC") begin S('h', 'M'); R_AOvC(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AOvC(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAOvC.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AOvC(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAOvC.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AOvC(var Pg: Page "P7 AOvC") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AList(var P: TestPage "P7 AList") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AList(var P: TestPage "P7 AList") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AList(var P: TestPage "P7 AList") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AList(var Pg: Page "P7 AList"; var P: TestPage "P7 AList") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AList(var P: TestPage "P7 AList") begin S('h', 'P'); R_AList(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AList(var Pg: Page "P7 AList") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AList(var P: TestPage "P7 AList") begin S('h', 'M'); R_AList(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AList(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAList.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AList(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAList.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AList(var Pg: Page "P7 AList") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_ADict(var P: TestPage "P7 ADict") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ADict(var P: TestPage "P7 ADict") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ADict(var P: TestPage "P7 ADict") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ADict(var Pg: Page "P7 ADict"; var P: TestPage "P7 ADict") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_ADict(var P: TestPage "P7 ADict") begin S('h', 'P'); R_ADict(P); end;
    [TryFunction] local procedure TryCall_Try_PH_ADict(var Pg: Page "P7 ADict") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_ADict(var P: TestPage "P7 ADict") begin S('h', 'M'); R_ADict(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_ADict(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdADict.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_ADict(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoADict.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_ADict(var Pg: Page "P7 ADict") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AConv(var P: TestPage "P7 AConv") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AConv(var P: TestPage "P7 AConv") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AConv(var P: TestPage "P7 AConv") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AConv(var Pg: Page "P7 AConv"; var P: TestPage "P7 AConv") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AConv(var P: TestPage "P7 AConv") begin S('h', 'P'); R_AConv(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AConv(var Pg: Page "P7 AConv") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AConv(var P: TestPage "P7 AConv") begin S('h', 'M'); R_AConv(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AConv(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAConv.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AConv(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAConv.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AConv(var Pg: Page "P7 AConv") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_ACRun(var P: TestPage "P7 ACRun") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ACRun(var P: TestPage "P7 ACRun") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ACRun(var P: TestPage "P7 ACRun") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ACRun(var Pg: Page "P7 ACRun"; var P: TestPage "P7 ACRun") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_ACRun(var P: TestPage "P7 ACRun") begin S('h', 'P'); R_ACRun(P); end;
    [TryFunction] local procedure TryCall_Try_PH_ACRun(var Pg: Page "P7 ACRun") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_ACRun(var P: TestPage "P7 ACRun") begin S('h', 'M'); R_ACRun(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_ACRun(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdACRun.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_ACRun(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoACRun.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_ACRun(var Pg: Page "P7 ACRun") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_ATry(var P: TestPage "P7 ATry") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ATry(var P: TestPage "P7 ATry") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ATry(var P: TestPage "P7 ATry") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ATry(var Pg: Page "P7 ATry"; var P: TestPage "P7 ATry") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_ATry(var P: TestPage "P7 ATry") begin S('h', 'P'); R_ATry(P); end;
    [TryFunction] local procedure TryCall_Try_PH_ATry(var Pg: Page "P7 ATry") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_ATry(var P: TestPage "P7 ATry") begin S('h', 'M'); R_ATry(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_ATry(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdATry.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_ATry(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoATry.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_ATry(var Pg: Page "P7 ATry") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AJson(var P: TestPage "P7 AJson") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AJson(var P: TestPage "P7 AJson") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AJson(var P: TestPage "P7 AJson") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AJson(var Pg: Page "P7 AJson"; var P: TestPage "P7 AJson") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AJson(var P: TestPage "P7 AJson") begin S('h', 'P'); R_AJson(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AJson(var Pg: Page "P7 AJson") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AJson(var P: TestPage "P7 AJson") begin S('h', 'M'); R_AJson(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AJson(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAJson.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AJson(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAJson.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AJson(var Pg: Page "P7 AJson") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_ON_AXmlE(var P: TestPage "P7 AXmlE") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AXmlE(var P: TestPage "P7 AXmlE") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AXmlE(var P: TestPage "P7 AXmlE") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AXmlE(var Pg: Page "P7 AXmlE"; var P: TestPage "P7 AXmlE") begin P.Trap(); Pg.Run(); end;
    [PageHandler] procedure PH_AXmlE(var P: TestPage "P7 AXmlE") begin S('h', 'P'); R_AXmlE(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AXmlE(var Pg: Page "P7 AXmlE") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AXmlE(var P: TestPage "P7 AXmlE") begin S('h', 'M'); R_AXmlE(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AXmlE(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAXmlE.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_AC_AXmlE(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.GoAXmlE.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AXmlE(var Pg: Page "P7 AXmlE") begin Pg.RunModal(); end;
    [PageHandler] procedure PH_AFerr(var P: TestPage "P7 AFerr") begin S('h', 'P'); R_AFerr(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AFerr(var Pg: Page "P7 AFerr") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AFerr(var P: TestPage "P7 AFerr") begin S('h', 'M'); R_AFerr(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AFerr(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAFerr.Invoke(); end;
    [PageHandler] procedure PH_AInsRead(var P: TestPage "P7 AInsRead") begin S('h', 'P'); R_AInsRead(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AInsRead(var Pg: Page "P7 AInsRead") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AInsRead(var P: TestPage "P7 AInsRead") begin S('h', 'M'); R_AInsRead(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AInsRead(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAInsRead.Invoke(); end;
    [PageHandler] procedure PH_AEval(var P: TestPage "P7 AEval") begin S('h', 'P'); R_AEval(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AEval(var Pg: Page "P7 AEval") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AEval(var P: TestPage "P7 AEval") begin S('h', 'M'); R_AEval(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AEval(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAEval.Invoke(); end;
    [PageHandler] procedure PH_AOvf(var P: TestPage "P7 AOvf") begin S('h', 'P'); R_AOvf(P); end;
    [ModalPageHandler] procedure H_AOvf(var P: TestPage "P7 AOvf") begin S('h', 'M'); R_AOvf(P);  end;
    [PageHandler] procedure PH_AArr(var P: TestPage "P7 AArr") begin S('h', 'P'); R_AArr(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AArr(var Pg: Page "P7 AArr") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AArr(var P: TestPage "P7 AArr") begin S('h', 'M'); R_AArr(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AArr(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAArr.Invoke(); end;
    [PageHandler] procedure PH_AVal(var P: TestPage "P7 AVal") begin S('h', 'P'); R_AVal(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AVal(var Pg: Page "P7 AVal") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AVal(var P: TestPage "P7 AVal") begin S('h', 'M'); R_AVal(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AVal(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAVal.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OE_AErr(var P: TestPage "P7 AErr") begin P.OpenEdit(); end;
    [PageHandler] procedure PH_AErr(var P: TestPage "P7 AErr") begin S('h', 'P'); R_AErr(P); end;
    [TryFunction] local procedure TryCall_Try_PH_AErr(var Pg: Page "P7 AErr") begin Pg.Run(); end;
    [ModalPageHandler] procedure H_AErr(var P: TestPage "P7 AErr") begin S('h', 'M'); R_AErr(P);  end;
    [TryFunction] local procedure TryCall_Try_EA_AErr(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.EdAErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_MH_AErr(var Pg: Page "P7 AErr") begin Pg.RunModal(); end;
    [PageHandler] procedure PH_ATf(var P: TestPage "P7 ATf") begin S('h', 'P'); R_ATf(P); end;
    [ModalPageHandler] procedure H_ATf(var P: TestPage "P7 ATf") begin S('h', 'M'); R_ATf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_ATf(var Pg: Page "P7 ATf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_EADf_AErr(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.DfAErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_EADf_AFerr(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.DfAFerr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_EADf_AFF(var L: TestPage "P7 Launch") begin L.OpenEdit(); L.DfAFF.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OE_NavErr(var P: TestPage "P7 NavErr") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_NavErr(var P: TestPage "P7 NavErr") begin S('h', 'M'); R_NavErr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_NavErr(var Pg: Page "P7 NavErr") begin Pg.RunModal(); end;
    [ModalPageHandler] procedure H_NavTf(var P: TestPage "P7 NavTf") begin S('h', 'M'); R_NavTf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_NavTf(var Pg: Page "P7 NavTf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_OE_NavFerr(var P: TestPage "P7 NavFerr") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_NavFerr(var P: TestPage "P7 NavFerr") begin S('h', 'M'); R_NavFerr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_NavFerr(var Pg: Page "P7 NavFerr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_OE_CnfErr(var P: TestPage "P7 CnfErr") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_CnfErr(var P: TestPage "P7 CnfErr") begin S('h', 'M'); R_CnfErr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_CnfErr(var Pg: Page "P7 CnfErr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_OE_CnfTf(var P: TestPage "P7 CnfTf") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_CnfTf(var P: TestPage "P7 CnfTf") begin S('h', 'M'); R_CnfTf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_CnfTf(var Pg: Page "P7 CnfTf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_OE_CnfFerr(var P: TestPage "P7 CnfFerr") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('h', 'M'); R_CnfFerr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_CnfFerr(var Pg: Page "P7 CnfFerr") begin Pg.RunModal(); end;

    [TryFunction] local procedure Tpe_AFF(var P: TestPage "P7 AFF") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AFF(var P: TestPage "P7 AFF") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AFF(var P: TestPage "P7 AFF") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AFF(var P: TestPage "P7 AFF") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AFF(var P: TestPage "P7 AFF") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AFS(var P: TestPage "P7 AFS") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AFS(var P: TestPage "P7 AFS") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AFS(var P: TestPage "P7 AFS") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AFS(var P: TestPage "P7 AFS") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AFS(var P: TestPage "P7 AFS") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AFL(var P: TestPage "P7 AFL") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AFL(var P: TestPage "P7 AFL") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AFL(var P: TestPage "P7 AFL") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AFL(var P: TestPage "P7 AFL") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AFL(var P: TestPage "P7 AFL") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AMod(var P: TestPage "P7 AMod") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AMod(var P: TestPage "P7 AMod") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AMod(var P: TestPage "P7 AMod") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AMod(var P: TestPage "P7 AMod") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AMod(var P: TestPage "P7 AMod") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ADel(var P: TestPage "P7 ADel") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ADel(var P: TestPage "P7 ADel") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ADel(var P: TestPage "P7 ADel") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ADel(var P: TestPage "P7 ADel") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ADel(var P: TestPage "P7 ADel") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ARen(var P: TestPage "P7 ARen") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ARen(var P: TestPage "P7 ARen") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ARen(var P: TestPage "P7 ARen") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ARen(var P: TestPage "P7 ARen") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ARen(var P: TestPage "P7 ARen") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AOvC(var P: TestPage "P7 AOvC") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AOvC(var P: TestPage "P7 AOvC") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AOvC(var P: TestPage "P7 AOvC") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AOvC(var P: TestPage "P7 AOvC") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AOvC(var P: TestPage "P7 AOvC") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AList(var P: TestPage "P7 AList") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AList(var P: TestPage "P7 AList") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AList(var P: TestPage "P7 AList") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AList(var P: TestPage "P7 AList") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AList(var P: TestPage "P7 AList") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ADict(var P: TestPage "P7 ADict") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ADict(var P: TestPage "P7 ADict") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ADict(var P: TestPage "P7 ADict") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ADict(var P: TestPage "P7 ADict") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ADict(var P: TestPage "P7 ADict") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AConv(var P: TestPage "P7 AConv") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AConv(var P: TestPage "P7 AConv") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AConv(var P: TestPage "P7 AConv") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AConv(var P: TestPage "P7 AConv") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AConv(var P: TestPage "P7 AConv") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ACRun(var P: TestPage "P7 ACRun") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ACRun(var P: TestPage "P7 ACRun") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ACRun(var P: TestPage "P7 ACRun") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ACRun(var P: TestPage "P7 ACRun") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ACRun(var P: TestPage "P7 ACRun") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ATry(var P: TestPage "P7 ATry") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ATry(var P: TestPage "P7 ATry") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ATry(var P: TestPage "P7 ATry") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ATry(var P: TestPage "P7 ATry") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ATry(var P: TestPage "P7 ATry") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AJson(var P: TestPage "P7 AJson") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AJson(var P: TestPage "P7 AJson") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AJson(var P: TestPage "P7 AJson") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AJson(var P: TestPage "P7 AJson") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AJson(var P: TestPage "P7 AJson") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AXmlE(var P: TestPage "P7 AXmlE") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AXmlE(var P: TestPage "P7 AXmlE") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AXmlE(var P: TestPage "P7 AXmlE") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AXmlE(var P: TestPage "P7 AXmlE") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AXmlE(var P: TestPage "P7 AXmlE") begin S('nameE', P.NameF.Editable()); end;
    local procedure R_AFerr(var P: TestPage "P7 AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
    local procedure R_AInsRead(var P: TestPage "P7 AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
    local procedure R_AEval(var P: TestPage "P7 AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
    local procedure R_AOvf(var P: TestPage "P7 AOvf") begin S('n0', Cnt.Get()); if not Tpe_AOvf(P) then E('pe'); if not Tcap_AOvf(P) then E('cap'); if not Tno_AOvf(P) then E('no'); if not Tname_AOvf(P) then E('name'); if not TnameE_AOvf(P) then E('nameE'); end;
    local procedure R_AArr(var P: TestPage "P7 AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
    local procedure R_AVal(var P: TestPage "P7 AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
    [TryFunction] local procedure Tpe_AErr(var P: TestPage "P7 AErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AErr(var P: TestPage "P7 AErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AErr(var P: TestPage "P7 AErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AErr(var P: TestPage "P7 AErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AErr(var P: TestPage "P7 AErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ATf(var P: TestPage "P7 ATf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ATf(var P: TestPage "P7 ATf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ATf(var P: TestPage "P7 ATf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ATf(var P: TestPage "P7 ATf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ATf(var P: TestPage "P7 ATf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_NavErr(var P: TestPage "P7 NavErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavErr(var P: TestPage "P7 NavErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavErr(var P: TestPage "P7 NavErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavErr(var P: TestPage "P7 NavErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_NavErr(var P: TestPage "P7 NavErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_NavTf(var P: TestPage "P7 NavTf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavTf(var P: TestPage "P7 NavTf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavTf(var P: TestPage "P7 NavTf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavTf(var P: TestPage "P7 NavTf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_NavTf(var P: TestPage "P7 NavTf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_NavFerr(var P: TestPage "P7 NavFerr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_NavFerr(var P: TestPage "P7 NavFerr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_NavFerr(var P: TestPage "P7 NavFerr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_NavFerr(var P: TestPage "P7 NavFerr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_NavFerr(var P: TestPage "P7 NavFerr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_CnfErr(var P: TestPage "P7 CnfErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_CnfErr(var P: TestPage "P7 CnfErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_CnfErr(var P: TestPage "P7 CnfErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_CnfErr(var P: TestPage "P7 CnfErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_CnfErr(var P: TestPage "P7 CnfErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_CnfTf(var P: TestPage "P7 CnfTf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_CnfTf(var P: TestPage "P7 CnfTf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_CnfTf(var P: TestPage "P7 CnfTf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_CnfTf(var P: TestPage "P7 CnfTf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_CnfTf(var P: TestPage "P7 CnfTf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_CnfFerr(var P: TestPage "P7 CnfFerr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AFerr(var P: TestPage "P7 AFerr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AFerr(var P: TestPage "P7 AFerr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AFerr(var P: TestPage "P7 AFerr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AFerr(var P: TestPage "P7 AFerr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AFerr(var P: TestPage "P7 AFerr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P7 AInsRead") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P7 AInsRead") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AInsRead(var P: TestPage "P7 AInsRead") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AInsRead(var P: TestPage "P7 AInsRead") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P7 AInsRead") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AEval(var P: TestPage "P7 AEval") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AEval(var P: TestPage "P7 AEval") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AEval(var P: TestPage "P7 AEval") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AEval(var P: TestPage "P7 AEval") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AEval(var P: TestPage "P7 AEval") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AOvf(var P: TestPage "P7 AOvf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AOvf(var P: TestPage "P7 AOvf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AOvf(var P: TestPage "P7 AOvf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AOvf(var P: TestPage "P7 AOvf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AOvf(var P: TestPage "P7 AOvf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AArr(var P: TestPage "P7 AArr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AArr(var P: TestPage "P7 AArr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AArr(var P: TestPage "P7 AArr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AArr(var P: TestPage "P7 AArr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AArr(var P: TestPage "P7 AArr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AVal(var P: TestPage "P7 AVal") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AVal(var P: TestPage "P7 AVal") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AVal(var P: TestPage "P7 AVal") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AVal(var P: TestPage "P7 AVal") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AVal(var P: TestPage "P7 AVal") begin S('nameE', P.NameF.Editable()); end;
    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
