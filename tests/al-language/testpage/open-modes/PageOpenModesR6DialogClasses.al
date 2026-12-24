// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): the error class of OnNewRecord by route and by what catches it, with and without a Caption. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77000 "P6A Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77001 "P6A Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
page 77000 "P6A AFerr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AFerr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.FieldError(Name); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77001 "P6A AIns"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AIns';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77002 "P6A AEval"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AEval';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Evaluate(I, 'abc'); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77003 "P6A AOvf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AOvf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); I := 2147483647; I := I + 1; end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77004 "P6A AArr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AArr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); I := 5; Arr[I] := 1; end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77005 "P6A AVal"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AVal';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rel.Validate(Ref, 'NOPE'); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77006 "P6A AGet"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AGet';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other.Get('NOPE'); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77007 "P6A ATf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ATf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77008 "P6A AErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77009 "P6A AEmpty"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AEmpty';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error(''); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77010 "P6A AInfo"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AInfo';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error(ErrorInfo.Create('info boom')); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77011 "P6A ANone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ANone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add();  end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77012 "P6A MlErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    CaptionML = ENU = 'Ml MlErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77013 "P6A MlTf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    CaptionML = ENU = 'Ml MlTf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P6A Count"; 
}
page 77014 "P6A MlNone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    CaptionML = ENU = 'Ml MlNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add();  end;
    var Cnt: Codeunit "P6A Count"; 
}
codeunit 77002 "P6A CR CR_ON_AFerr" { trigger OnRun() var P: TestPage "P6A AFerr"; begin P.OpenNew(); S('in', 'ok'); R_AFerr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77003 "P6A CR CR_OE_AFerr" { trigger OnRun() var P: TestPage "P6A AFerr"; begin P.OpenEdit(); S('in', 'ok'); R_AFerr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77004 "P6A CR CR_OV_AFerr" { trigger OnRun() var P: TestPage "P6A AFerr"; begin P.OpenView(); S('in', 'ok'); R_AFerr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77005 "P6A CR CR_TR_AFerr" { trigger OnRun() var Pg: Page "P6A AFerr"; P: TestPage "P6A AFerr"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AFerr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77006 "P6A CR CR_MH_AFerr" { trigger OnRun() var Pg: Page "P6A AFerr"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77007 "P6A CR CR_AC_AFerr" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAFerr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77008 "P6A CR CR_ON_AIns" { trigger OnRun() var P: TestPage "P6A AIns"; begin P.OpenNew(); S('in', 'ok'); R_AIns(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77009 "P6A CR CR_OE_AIns" { trigger OnRun() var P: TestPage "P6A AIns"; begin P.OpenEdit(); S('in', 'ok'); R_AIns(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77010 "P6A CR CR_OV_AIns" { trigger OnRun() var P: TestPage "P6A AIns"; begin P.OpenView(); S('in', 'ok'); R_AIns(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77011 "P6A CR CR_TR_AIns" { trigger OnRun() var Pg: Page "P6A AIns"; P: TestPage "P6A AIns"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AIns(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77012 "P6A CR CR_MH_AIns" { trigger OnRun() var Pg: Page "P6A AIns"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77013 "P6A CR CR_AC_AIns" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAIns.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77014 "P6A CR CR_ON_AEval" { trigger OnRun() var P: TestPage "P6A AEval"; begin P.OpenNew(); S('in', 'ok'); R_AEval(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77015 "P6A CR CR_OE_AEval" { trigger OnRun() var P: TestPage "P6A AEval"; begin P.OpenEdit(); S('in', 'ok'); R_AEval(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77016 "P6A CR CR_OV_AEval" { trigger OnRun() var P: TestPage "P6A AEval"; begin P.OpenView(); S('in', 'ok'); R_AEval(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77017 "P6A CR CR_TR_AEval" { trigger OnRun() var Pg: Page "P6A AEval"; P: TestPage "P6A AEval"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AEval(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77018 "P6A CR CR_MH_AEval" { trigger OnRun() var Pg: Page "P6A AEval"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77019 "P6A CR CR_AC_AEval" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAEval.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77020 "P6A CR CR_MH_AOvf" { trigger OnRun() var Pg: Page "P6A AOvf"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AOvf(var P: TestPage "P6A AOvf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AOvf(var P: TestPage "P6A AOvf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AOvf(var P: TestPage "P6A AOvf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AOvf(var P: TestPage "P6A AOvf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AOvf(var P: TestPage "P6A AOvf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AOvf(var P: TestPage "P6A AOvf") begin S('n0', Cnt.Get()); if not Tpe_AOvf(P) then E('pe'); if not Tcap_AOvf(P) then E('cap'); if not Tno_AOvf(P) then E('no'); if not Tname_AOvf(P) then E('name'); if not TnameE_AOvf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77021 "P6A CR CR_AC_AOvf" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAOvf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AOvf(var P: TestPage "P6A AOvf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AOvf(var P: TestPage "P6A AOvf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AOvf(var P: TestPage "P6A AOvf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AOvf(var P: TestPage "P6A AOvf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AOvf(var P: TestPage "P6A AOvf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AOvf(var P: TestPage "P6A AOvf") begin S('n0', Cnt.Get()); if not Tpe_AOvf(P) then E('pe'); if not Tcap_AOvf(P) then E('cap'); if not Tno_AOvf(P) then E('no'); if not Tname_AOvf(P) then E('name'); if not TnameE_AOvf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77022 "P6A CR CR_ON_AArr" { trigger OnRun() var P: TestPage "P6A AArr"; begin P.OpenNew(); S('in', 'ok'); R_AArr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77023 "P6A CR CR_OE_AArr" { trigger OnRun() var P: TestPage "P6A AArr"; begin P.OpenEdit(); S('in', 'ok'); R_AArr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77024 "P6A CR CR_OV_AArr" { trigger OnRun() var P: TestPage "P6A AArr"; begin P.OpenView(); S('in', 'ok'); R_AArr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77025 "P6A CR CR_TR_AArr" { trigger OnRun() var Pg: Page "P6A AArr"; P: TestPage "P6A AArr"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AArr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77026 "P6A CR CR_MH_AArr" { trigger OnRun() var Pg: Page "P6A AArr"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77027 "P6A CR CR_AC_AArr" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAArr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77028 "P6A CR CR_ON_AVal" { trigger OnRun() var P: TestPage "P6A AVal"; begin P.OpenNew(); S('in', 'ok'); R_AVal(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77029 "P6A CR CR_OE_AVal" { trigger OnRun() var P: TestPage "P6A AVal"; begin P.OpenEdit(); S('in', 'ok'); R_AVal(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77030 "P6A CR CR_OV_AVal" { trigger OnRun() var P: TestPage "P6A AVal"; begin P.OpenView(); S('in', 'ok'); R_AVal(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77031 "P6A CR CR_TR_AVal" { trigger OnRun() var Pg: Page "P6A AVal"; P: TestPage "P6A AVal"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AVal(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77032 "P6A CR CR_MH_AVal" { trigger OnRun() var Pg: Page "P6A AVal"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77033 "P6A CR CR_AC_AVal" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAVal.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77034 "P6A CR CR_ON_AGet" { trigger OnRun() var P: TestPage "P6A AGet"; begin P.OpenNew(); S('in', 'ok'); R_AGet(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77035 "P6A CR CR_OE_AGet" { trigger OnRun() var P: TestPage "P6A AGet"; begin P.OpenEdit(); S('in', 'ok'); R_AGet(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77036 "P6A CR CR_OV_AGet" { trigger OnRun() var P: TestPage "P6A AGet"; begin P.OpenView(); S('in', 'ok'); R_AGet(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77037 "P6A CR CR_TR_AGet" { trigger OnRun() var Pg: Page "P6A AGet"; P: TestPage "P6A AGet"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AGet(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77038 "P6A CR CR_MH_AGet" { trigger OnRun() var Pg: Page "P6A AGet"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77039 "P6A CR CR_AC_AGet" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77040 "P6A CR CR_MH_ATf" { trigger OnRun() var Pg: Page "P6A ATf"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_ATf(var P: TestPage "P6A ATf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_ATf(var P: TestPage "P6A ATf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_ATf(var P: TestPage "P6A ATf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_ATf(var P: TestPage "P6A ATf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_ATf(var P: TestPage "P6A ATf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_ATf(var P: TestPage "P6A ATf") begin S('n0', Cnt.Get()); if not Tpe_ATf(P) then E('pe'); if not Tcap_ATf(P) then E('cap'); if not Tno_ATf(P) then E('no'); if not Tname_ATf(P) then E('name'); if not TnameE_ATf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77041 "P6A CR CR_AC_ATf" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoATf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_ATf(var P: TestPage "P6A ATf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_ATf(var P: TestPage "P6A ATf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_ATf(var P: TestPage "P6A ATf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_ATf(var P: TestPage "P6A ATf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_ATf(var P: TestPage "P6A ATf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_ATf(var P: TestPage "P6A ATf") begin S('n0', Cnt.Get()); if not Tpe_ATf(P) then E('pe'); if not Tcap_ATf(P) then E('cap'); if not Tno_ATf(P) then E('no'); if not Tname_ATf(P) then E('name'); if not TnameE_ATf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77042 "P6A CR CR_ON_AErr" { trigger OnRun() var P: TestPage "P6A AErr"; begin P.OpenNew(); S('in', 'ok'); R_AErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77043 "P6A CR CR_OE_AErr" { trigger OnRun() var P: TestPage "P6A AErr"; begin P.OpenEdit(); S('in', 'ok'); R_AErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77044 "P6A CR CR_OV_AErr" { trigger OnRun() var P: TestPage "P6A AErr"; begin P.OpenView(); S('in', 'ok'); R_AErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77045 "P6A CR CR_TR_AErr" { trigger OnRun() var Pg: Page "P6A AErr"; P: TestPage "P6A AErr"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77046 "P6A CR CR_MH_AErr" { trigger OnRun() var Pg: Page "P6A AErr"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77047 "P6A CR CR_AC_AErr" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77048 "P6A CR CR_ON_AEmpty" { trigger OnRun() var P: TestPage "P6A AEmpty"; begin P.OpenNew(); S('in', 'ok'); R_AEmpty(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77049 "P6A CR CR_OE_AEmpty" { trigger OnRun() var P: TestPage "P6A AEmpty"; begin P.OpenEdit(); S('in', 'ok'); R_AEmpty(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77050 "P6A CR CR_OV_AEmpty" { trigger OnRun() var P: TestPage "P6A AEmpty"; begin P.OpenView(); S('in', 'ok'); R_AEmpty(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77051 "P6A CR CR_TR_AEmpty" { trigger OnRun() var Pg: Page "P6A AEmpty"; P: TestPage "P6A AEmpty"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AEmpty(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77052 "P6A CR CR_MH_AEmpty" { trigger OnRun() var Pg: Page "P6A AEmpty"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77053 "P6A CR CR_AC_AEmpty" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAEmpty.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77054 "P6A CR CR_ON_AInfo" { trigger OnRun() var P: TestPage "P6A AInfo"; begin P.OpenNew(); S('in', 'ok'); R_AInfo(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77055 "P6A CR CR_OE_AInfo" { trigger OnRun() var P: TestPage "P6A AInfo"; begin P.OpenEdit(); S('in', 'ok'); R_AInfo(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77056 "P6A CR CR_OV_AInfo" { trigger OnRun() var P: TestPage "P6A AInfo"; begin P.OpenView(); S('in', 'ok'); R_AInfo(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77057 "P6A CR CR_TR_AInfo" { trigger OnRun() var Pg: Page "P6A AInfo"; P: TestPage "P6A AInfo"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AInfo(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77058 "P6A CR CR_MH_AInfo" { trigger OnRun() var Pg: Page "P6A AInfo"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77059 "P6A CR CR_AC_AInfo" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoAInfo.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77060 "P6A CR CR_ON_MlErr" { trigger OnRun() var P: TestPage "P6A MlErr"; begin P.OpenNew(); S('in', 'ok'); R_MlErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77061 "P6A CR CR_OE_MlErr" { trigger OnRun() var P: TestPage "P6A MlErr"; begin P.OpenEdit(); S('in', 'ok'); R_MlErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77062 "P6A CR CR_OV_MlErr" { trigger OnRun() var P: TestPage "P6A MlErr"; begin P.OpenView(); S('in', 'ok'); R_MlErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77063 "P6A CR CR_TR_MlErr" { trigger OnRun() var Pg: Page "P6A MlErr"; P: TestPage "P6A MlErr"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_MlErr(P);  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77064 "P6A CR CR_MH_MlErr" { trigger OnRun() var Pg: Page "P6A MlErr"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77065 "P6A CR CR_AC_MlErr" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoMlErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77066 "P6A CR CR_MH_MlTf" { trigger OnRun() var Pg: Page "P6A MlTf"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlTf(var P: TestPage "P6A MlTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlTf(var P: TestPage "P6A MlTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlTf(var P: TestPage "P6A MlTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlTf(var P: TestPage "P6A MlTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlTf(var P: TestPage "P6A MlTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlTf(var P: TestPage "P6A MlTf") begin S('n0', Cnt.Get()); if not Tpe_MlTf(P) then E('pe'); if not Tcap_MlTf(P) then E('cap'); if not Tno_MlTf(P) then E('no'); if not Tname_MlTf(P) then E('name'); if not TnameE_MlTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
codeunit 77067 "P6A CR CR_AC_MlTf" { trigger OnRun() var L: TestPage "P6A Launch"; begin L.OpenEdit(); L.GoMlTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6A Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_MlTf(var P: TestPage "P6A MlTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_MlTf(var P: TestPage "P6A MlTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_MlTf(var P: TestPage "P6A MlTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_MlTf(var P: TestPage "P6A MlTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_MlTf(var P: TestPage "P6A MlTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_MlTf(var P: TestPage "P6A MlTf") begin S('n0', Cnt.Get()); if not Tpe_MlTf(P) then E('pe'); if not Tcap_MlTf(P) then E('cap'); if not Tno_MlTf(P) then E('no'); if not Tname_MlTf(P) then E('name'); if not TnameE_MlTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6A Count"; }
page 77015 "P6A Launch" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoAFerr) { ApplicationArea = All; RunObject = page "P6A AFerr"; RunPageMode = Create; } action(GoAIns) { ApplicationArea = All; RunObject = page "P6A AIns"; RunPageMode = Create; } action(GoAEval) { ApplicationArea = All; RunObject = page "P6A AEval"; RunPageMode = Create; } action(GoAOvf) { ApplicationArea = All; RunObject = page "P6A AOvf"; RunPageMode = Create; } action(GoAArr) { ApplicationArea = All; RunObject = page "P6A AArr"; RunPageMode = Create; } action(GoAVal) { ApplicationArea = All; RunObject = page "P6A AVal"; RunPageMode = Create; } action(GoAGet) { ApplicationArea = All; RunObject = page "P6A AGet"; RunPageMode = Create; } action(GoATf) { ApplicationArea = All; RunObject = page "P6A ATf"; RunPageMode = Create; } action(GoAErr) { ApplicationArea = All; RunObject = page "P6A AErr"; RunPageMode = Create; } action(GoAEmpty) { ApplicationArea = All; RunObject = page "P6A AEmpty"; RunPageMode = Create; } action(GoAInfo) { ApplicationArea = All; RunObject = page "P6A AInfo"; RunPageMode = Create; } action(GoANone) { ApplicationArea = All; RunObject = page "P6A ANone"; RunPageMode = Create; } action(GoMlErr) { ApplicationArea = All; RunObject = page "P6A MlErr"; RunPageMode = Create; } action(GoMlTf) { ApplicationArea = All; RunObject = page "P6A MlTf"; RunPageMode = Create; } action(GoMlNone) { ApplicationArea = All; RunObject = page "P6A MlNone"; RunPageMode = Create; } } } var X: Integer; }
codeunit 77068 "P6A Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P6A Log"; Cnt: Codeunit "P6A Count";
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
    procedure Try_ON_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); if TryCall_Try_ON_AFerr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AFerr');
    end;
    [Test]
    procedure Ae_ON_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AFerr');
    end;
    [Test]
    procedure CR_ON_AFerr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'CR_ON_AFerr');
    end;
    [Test]
    procedure Try_OE_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); if TryCall_Try_OE_AFerr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AFerr');
    end;
    [Test]
    procedure Ae_OE_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AFerr');
    end;
    [Test]
    procedure CR_OE_AFerr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'CR_OE_AFerr');
    end;
    [Test]
    procedure Try_OV_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); if TryCall_Try_OV_AFerr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AFerr');
    end;
    [Test]
    procedure Ae_OV_AFerr()
    var P: TestPage "P6A AFerr";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AFerr');
    end;
    [Test]
    procedure CR_OV_AFerr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'CR_OV_AFerr');
    end;
    [Test]
    procedure Try_TR_AFerr()
    var Pg: Page "P6A AFerr"; P: TestPage "P6A AFerr";
    begin
        Clean(); if TryCall_Try_TR_AFerr(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AFerr');
    end;
    [Test]
    procedure Ae_TR_AFerr()
    var Pg: Page "P6A AFerr"; P: TestPage "P6A AFerr";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AFerr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AFerr');
    end;
    [Test]
    procedure CR_TR_AFerr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'CR_TR_AFerr');
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Try_MH_AFerr()
    var Pg: Page "P6A AFerr"; P6Used: Page "P6A AFerr";
    begin
        Clean(); if TryCall_Try_MH_AFerr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Try_MH_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Ae_MH_AFerr()
    var Pg: Page "P6A AFerr"; P6Used: Page "P6A AFerr";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'Ae_MH_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure CR_MH_AFerr()
    
    var P6Used: Page "P6A AFerr";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=FieldError for unspecified value of P6 Row.Name;code=NCLCSRTS:TableErrorStr;n=1;', Log.Get(), 'CR_MH_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Try_AC_AFerr()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AFerr";
    begin
        Clean(); if TryCall_Try_AC_AFerr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSide;n=1;', Log.Get(), 'Try_AC_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure Ae_AC_AFerr()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AFerr";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAFerr.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=You must specify Name in P6 Row No.=''''.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSide;n=1;', Log.Get(), 'Ae_AC_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AFerr')]
    procedure CR_AC_AFerr()
    
    var P6Used: Page "P6A AFerr";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AFerr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=You must specify Name in P6 Row No.=''''.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSide;n=1;', Log.Get(), 'CR_AC_AFerr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure CR_ON_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_ON_AIns');
    end;
    [Test]
    procedure CR_OE_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OE_AIns');
    end;
    [Test]
    procedure CR_OV_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OV_AIns');
    end;
    [Test]
    procedure CR_TR_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_TR_AIns');
    end;
    [Test]
    [HandlerFunctions('H_AIns')]
    procedure CR_MH_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=No;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_MH_AIns');
    end;
    [Test]
    [HandlerFunctions('H_AIns')]
    procedure CR_AC_AIns()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AIns") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AIns;no=;name=;nameE=Yes;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_AC_AIns');
    end;
    [Test]
    procedure Try_ON_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); if TryCall_Try_ON_AEval(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AEval');
    end;
    [Test]
    procedure Ae_ON_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AEval');
    end;
    [Test]
    procedure CR_ON_AEval()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'CR_ON_AEval');
    end;
    [Test]
    procedure Try_OE_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); if TryCall_Try_OE_AEval(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AEval');
    end;
    [Test]
    procedure Ae_OE_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AEval');
    end;
    [Test]
    procedure CR_OE_AEval()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'CR_OE_AEval');
    end;
    [Test]
    procedure Try_OV_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); if TryCall_Try_OV_AEval(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AEval');
    end;
    [Test]
    procedure Ae_OV_AEval()
    var P: TestPage "P6A AEval";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AEval');
    end;
    [Test]
    procedure CR_OV_AEval()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'CR_OV_AEval');
    end;
    [Test]
    procedure Try_TR_AEval()
    var Pg: Page "P6A AEval"; P: TestPage "P6A AEval";
    begin
        Clean(); if TryCall_Try_TR_AEval(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AEval');
    end;
    [Test]
    procedure Ae_TR_AEval()
    var Pg: Page "P6A AEval"; P: TestPage "P6A AEval";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AEval(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AEval');
    end;
    [Test]
    procedure CR_TR_AEval()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'CR_TR_AEval');
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Try_MH_AEval()
    var Pg: Page "P6A AEval"; P6Used: Page "P6A AEval";
    begin
        Clean(); if TryCall_Try_MH_AEval(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Ae_MH_AEval()
    var Pg: Page "P6A AEval"; P6Used: Page "P6A AEval";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure CR_MH_AEval()
    
    var P6Used: Page "P6A AEval";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=The value "<redacted>" can''t be evaluated into type Integer.;code=Evaluate:TargetInvocation;n=1;', Log.Get(), 'CR_MH_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Try_AC_AEval()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AEval";
    begin
        Clean(); if TryCall_Try_AC_AEval(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:Evaluate;n=1;', Log.Get(), 'Try_AC_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure Ae_AC_AEval()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AEval";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAEval.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The value "abc" can''t be evaluated into type Integer.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:Evaluate;n=1;', Log.Get(), 'Ae_AC_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AEval')]
    procedure CR_AC_AEval()
    
    var P6Used: Page "P6A AEval";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AEval") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The value "abc" can''t be evaluated into type Integer.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:Evaluate;n=1;', Log.Get(), 'CR_AC_AEval');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Ae_ON_AOvf()
    var P: TestPage "P6A AOvf";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AOvf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AOvf');
    end;
    [Test]
    procedure Ae_OE_AOvf()
    var P: TestPage "P6A AOvf";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AOvf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AOvf');
    end;
    [Test]
    procedure Ae_OV_AOvf()
    var P: TestPage "P6A AOvf";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AOvf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AOvf');
    end;
    [Test]
    procedure Ae_TR_AOvf()
    var Pg: Page "P6A AOvf"; P: TestPage "P6A AOvf";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AOvf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Arithmetic operation resulted in an overflow.;code=AL:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AOvf');
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure Try_MH_AOvf()
    var Pg: Page "P6A AOvf"; P6Used: Page "P6A AOvf";
    begin
        Clean(); if TryCall_Try_MH_AOvf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Arithmetic operation resulted in an overflow.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Try_MH_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure Ae_MH_AOvf()
    var Pg: Page "P6A AOvf"; P6Used: Page "P6A AOvf";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Ae_MH_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure CR_MH_AOvf()
    
    var P6Used: Page "P6A AOvf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AOvf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Arithmetic operation resulted in an overflow.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'CR_MH_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure Try_AC_AOvf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AOvf";
    begin
        Clean(); if TryCall_Try_AC_AOvf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Arithmetic operation resulted in an overflow.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:AL;n=1;', Log.Get(), 'Try_AC_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure Ae_AC_AOvf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AOvf";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAOvf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Arithmetic operation resulted in an overflow.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:AL;n=1;', Log.Get(), 'Ae_AC_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AOvf')]
    procedure CR_AC_AOvf()
    
    var P6Used: Page "P6A AOvf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AOvf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Arithmetic operation resulted in an overflow.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:AL;n=1;', Log.Get(), 'CR_AC_AOvf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); if TryCall_Try_ON_AArr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AArr');
    end;
    [Test]
    procedure Ae_ON_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AArr');
    end;
    [Test]
    procedure CR_ON_AArr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'CR_ON_AArr');
    end;
    [Test]
    procedure Try_OE_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); if TryCall_Try_OE_AArr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AArr');
    end;
    [Test]
    procedure Ae_OE_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AArr');
    end;
    [Test]
    procedure CR_OE_AArr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'CR_OE_AArr');
    end;
    [Test]
    procedure Try_OV_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); if TryCall_Try_OV_AArr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AArr');
    end;
    [Test]
    procedure Ae_OV_AArr()
    var P: TestPage "P6A AArr";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AArr');
    end;
    [Test]
    procedure CR_OV_AArr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'CR_OV_AArr');
    end;
    [Test]
    procedure Try_TR_AArr()
    var Pg: Page "P6A AArr"; P: TestPage "P6A AArr";
    begin
        Clean(); if TryCall_Try_TR_AArr(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AArr');
    end;
    [Test]
    procedure Ae_TR_AArr()
    var Pg: Page "P6A AArr"; P: TestPage "P6A AArr";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AArr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AArr');
    end;
    [Test]
    procedure CR_TR_AArr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'CR_TR_AArr');
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure Try_MH_AArr()
    var Pg: Page "P6A AArr"; P6Used: Page "P6A AArr";
    begin
        Clean(); if TryCall_Try_MH_AArr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'Try_MH_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure Ae_MH_AArr()
    var Pg: Page "P6A AArr"; P6Used: Page "P6A AArr";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'Ae_MH_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure CR_MH_AArr()
    
    var P6Used: Page "P6A AArr";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Index out of bounds.;code=IndexOutOfBounds:TargetInvocation;n=1;', Log.Get(), 'CR_MH_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure Try_AC_AArr()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AArr";
    begin
        Clean(); if TryCall_Try_AC_AArr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:IndexOutOfBounds;n=1;', Log.Get(), 'Try_AC_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure Ae_AC_AArr()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AArr";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAArr.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Index out of bounds.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:IndexOutOfBounds;n=1;', Log.Get(), 'Ae_AC_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AArr')]
    procedure CR_AC_AArr()
    
    var P6Used: Page "P6A AArr";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AArr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Index out of bounds.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:IndexOutOfBounds;n=1;', Log.Get(), 'CR_AC_AArr');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AVal()
    var P: TestPage "P6A AVal";
    begin
        Clean(); if TryCall_Try_ON_AVal(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AVal(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AVal');
    end;
    [Test]
    procedure CR_ON_AVal()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_AVal');
    end;
    [Test]
    procedure Try_OE_AVal()
    var P: TestPage "P6A AVal";
    begin
        Clean(); if TryCall_Try_OE_AVal(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AVal(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AVal');
    end;
    [Test]
    procedure CR_OE_AVal()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_AVal');
    end;
    [Test]
    procedure Try_OV_AVal()
    var P: TestPage "P6A AVal";
    begin
        Clean(); if TryCall_Try_OV_AVal(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AVal(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AVal');
    end;
    [Test]
    procedure CR_OV_AVal()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_AVal');
    end;
    [Test]
    procedure Try_TR_AVal()
    var Pg: Page "P6A AVal"; P: TestPage "P6A AVal";
    begin
        Clean(); if TryCall_Try_TR_AVal(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AVal(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AVal');
    end;
    [Test]
    procedure CR_TR_AVal()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_AVal');
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure Try_MH_AVal()
    var Pg: Page "P6A AVal";
    begin
        Clean(); if TryCall_Try_MH_AVal(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AVal');
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure CR_MH_AVal()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AVal;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_AVal');
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure Try_AC_AVal()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AVal";
    begin
        Clean(); if TryCall_Try_AC_AVal(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The field Ref of table P6 Rel contains a value (NOPE) that cannot be found in the related table (P6 Aux).;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped;n=1;', Log.Get(), 'Try_AC_AVal');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure Ae_AC_AVal()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A AVal";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAVal.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The field Ref of table P6 Rel contains a value (NOPE) that cannot be found in the related table (P6 Aux).;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped;n=1;', Log.Get(), 'Ae_AC_AVal');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AVal')]
    procedure CR_AC_AVal()
    
    var P6Used: Page "P6A AVal";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AVal") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The field Ref of table P6 Rel contains a value (NOPE) that cannot be found in the related table (P6 Aux).;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped;n=1;', Log.Get(), 'CR_AC_AVal');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AGet()
    var P: TestPage "P6A AGet";
    begin
        Clean(); if TryCall_Try_ON_AGet(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AGet(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AGet');
    end;
    [Test]
    procedure CR_ON_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_AGet');
    end;
    [Test]
    procedure Try_OE_AGet()
    var P: TestPage "P6A AGet";
    begin
        Clean(); if TryCall_Try_OE_AGet(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AGet(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AGet');
    end;
    [Test]
    procedure CR_OE_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_AGet');
    end;
    [Test]
    procedure Try_OV_AGet()
    var P: TestPage "P6A AGet";
    begin
        Clean(); if TryCall_Try_OV_AGet(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AGet(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AGet');
    end;
    [Test]
    procedure CR_OV_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_AGet');
    end;
    [Test]
    procedure Try_TR_AGet()
    var Pg: Page "P6A AGet"; P: TestPage "P6A AGet";
    begin
        Clean(); if TryCall_Try_TR_AGet(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AGet(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AGet');
    end;
    [Test]
    procedure CR_TR_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_AGet');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure Try_MH_AGet()
    var Pg: Page "P6A AGet";
    begin
        Clean(); if TryCall_Try_MH_AGet(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AGet');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure CR_MH_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AGet;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_AGet');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure Try_AC_AGet()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_AGet(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AGet;no=;name=;nameE=Yes;ret=true;n=2;', Log.Get(), 'Try_AC_AGet');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure CR_AC_AGet()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AGet") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap AGet;no=;name=;nameE=Yes;in=ok;ret=true;n=2;', Log.Get(), 'CR_AC_AGet');
    end;
    [Test]
    procedure Ae_ON_ATf()
    var P: TestPage "P6A ATf";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_ATf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_ATf');
    end;
    [Test]
    procedure Ae_OE_ATf()
    var P: TestPage "P6A ATf";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_ATf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_ATf');
    end;
    [Test]
    procedure Ae_OV_ATf()
    var P: TestPage "P6A ATf";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_ATf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_ATf');
    end;
    [Test]
    procedure Ae_TR_ATf()
    var Pg: Page "P6A ATf"; P: TestPage "P6A ATf";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_ATf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_ATf');
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Try_MH_ATf()
    var Pg: Page "P6A ATf"; P6Used: Page "P6A ATf";
    begin
        Clean(); if TryCall_Try_MH_ATf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Try_MH_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Ae_MH_ATf()
    var Pg: Page "P6A ATf"; P6Used: Page "P6A ATf";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Ae_MH_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure CR_MH_ATf()
    
    var P6Used: Page "P6A ATf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_ATf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'CR_MH_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Try_AC_ATf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A ATf";
    begin
        Clean(); if TryCall_Try_AC_ATf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_AC_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure Ae_AC_ATf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A ATf";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoATf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_AC_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_ATf')]
    procedure CR_AC_ATf()
    
    var P6Used: Page "P6A ATf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_ATf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_AC_ATf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Try_ON_AErr()
    var P: TestPage "P6A AErr";
    begin
        Clean(); if TryCall_Try_ON_AErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AErr');
    end;
    [Test]
    procedure CR_ON_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_AErr');
    end;
    [Test]
    procedure Try_OE_AErr()
    var P: TestPage "P6A AErr";
    begin
        Clean(); if TryCall_Try_OE_AErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AErr');
    end;
    [Test]
    procedure CR_OE_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_AErr');
    end;
    [Test]
    procedure Try_OV_AErr()
    var P: TestPage "P6A AErr";
    begin
        Clean(); if TryCall_Try_OV_AErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AErr');
    end;
    [Test]
    procedure CR_OV_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_AErr');
    end;
    [Test]
    procedure Try_TR_AErr()
    var Pg: Page "P6A AErr"; P: TestPage "P6A AErr";
    begin
        Clean(); if TryCall_Try_TR_AErr(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AErr');
    end;
    [Test]
    procedure CR_TR_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Try_MH_AErr()
    var Pg: Page "P6A AErr";
    begin
        Clean(); if TryCall_Try_MH_AErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure CR_MH_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure Try_AC_AErr()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_AErr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_AErr');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure CR_AC_AErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AErr;no=;name=;nameE=Yes;in=ok;ret=true;n=1;', Log.Get(), 'CR_AC_AErr');
    end;
    [Test]
    procedure Try_ON_AEmpty()
    var P: TestPage "P6A AEmpty";
    begin
        Clean(); if TryCall_Try_ON_AEmpty(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEmpty(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AEmpty');
    end;
    [Test]
    procedure CR_ON_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_AEmpty');
    end;
    [Test]
    procedure Try_OE_AEmpty()
    var P: TestPage "P6A AEmpty";
    begin
        Clean(); if TryCall_Try_OE_AEmpty(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEmpty(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AEmpty');
    end;
    [Test]
    procedure CR_OE_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_AEmpty');
    end;
    [Test]
    procedure Try_OV_AEmpty()
    var P: TestPage "P6A AEmpty";
    begin
        Clean(); if TryCall_Try_OV_AEmpty(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEmpty(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AEmpty');
    end;
    [Test]
    procedure CR_OV_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_AEmpty');
    end;
    [Test]
    procedure Try_TR_AEmpty()
    var Pg: Page "P6A AEmpty"; P: TestPage "P6A AEmpty";
    begin
        Clean(); if TryCall_Try_TR_AEmpty(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AEmpty(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AEmpty');
    end;
    [Test]
    procedure CR_TR_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_AEmpty');
    end;
    [Test]
    [HandlerFunctions('H_AEmpty')]
    procedure Try_MH_AEmpty()
    var Pg: Page "P6A AEmpty";
    begin
        Clean(); if TryCall_Try_MH_AEmpty(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AEmpty');
    end;
    [Test]
    [HandlerFunctions('H_AEmpty')]
    procedure CR_MH_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_AEmpty');
    end;
    [Test]
    [HandlerFunctions('H_AEmpty')]
    procedure Try_AC_AEmpty()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_AEmpty(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_AEmpty');
    end;
    [Test]
    [HandlerFunctions('H_AEmpty')]
    procedure CR_AC_AEmpty()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AEmpty") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AEmpty;no=;name=;nameE=Yes;in=ok;ret=true;n=1;', Log.Get(), 'CR_AC_AEmpty');
    end;
    [Test]
    procedure Try_ON_AInfo()
    var P: TestPage "P6A AInfo";
    begin
        Clean(); if TryCall_Try_ON_AInfo(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInfo(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_AInfo');
    end;
    [Test]
    procedure CR_ON_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_AInfo');
    end;
    [Test]
    procedure Try_OE_AInfo()
    var P: TestPage "P6A AInfo";
    begin
        Clean(); if TryCall_Try_OE_AInfo(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInfo(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_AInfo');
    end;
    [Test]
    procedure CR_OE_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_AInfo');
    end;
    [Test]
    procedure Try_OV_AInfo()
    var P: TestPage "P6A AInfo";
    begin
        Clean(); if TryCall_Try_OV_AInfo(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInfo(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_AInfo');
    end;
    [Test]
    procedure CR_OV_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_AInfo');
    end;
    [Test]
    procedure Try_TR_AInfo()
    var Pg: Page "P6A AInfo"; P: TestPage "P6A AInfo";
    begin
        Clean(); if TryCall_Try_TR_AInfo(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInfo(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_AInfo');
    end;
    [Test]
    procedure CR_TR_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_AInfo');
    end;
    [Test]
    [HandlerFunctions('H_AInfo')]
    procedure Try_MH_AInfo()
    var Pg: Page "P6A AInfo";
    begin
        Clean(); if TryCall_Try_MH_AInfo(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_AInfo');
    end;
    [Test]
    [HandlerFunctions('H_AInfo')]
    procedure CR_MH_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_AInfo');
    end;
    [Test]
    [HandlerFunctions('H_AInfo')]
    procedure Try_AC_AInfo()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_AInfo(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_AInfo');
    end;
    [Test]
    [HandlerFunctions('H_AInfo')]
    procedure CR_AC_AInfo()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_AInfo") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInfo;no=;name=;nameE=Yes;in=ok;ret=true;n=1;', Log.Get(), 'CR_AC_AInfo');
    end;
    [Test]
    procedure Try_ON_ANone()
    var P: TestPage "P6A ANone";
    begin
        Clean(); if TryCall_Try_ON_ANone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ANone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_ANone');
    end;
    [Test]
    procedure Try_OE_ANone()
    var P: TestPage "P6A ANone";
    begin
        Clean(); if TryCall_Try_OE_ANone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ANone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_ANone');
    end;
    [Test]
    procedure Try_OV_ANone()
    var P: TestPage "P6A ANone";
    begin
        Clean(); if TryCall_Try_OV_ANone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ANone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_ANone');
    end;
    [Test]
    procedure Try_TR_ANone()
    var Pg: Page "P6A ANone"; P: TestPage "P6A ANone";
    begin
        Clean(); if TryCall_Try_TR_ANone(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_ANone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_ANone');
    end;
    [Test]
    [HandlerFunctions('H_ANone')]
    procedure Try_MH_ANone()
    var Pg: Page "P6A ANone";
    begin
        Clean(); if TryCall_Try_MH_ANone(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_ANone');
    end;
    [Test]
    [HandlerFunctions('H_ANone')]
    procedure Try_AC_ANone()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_ANone(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap ANone;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_ANone');
    end;
    [Test]
    procedure Try_ON_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); if TryCall_Try_ON_MlErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_MlErr');
    end;
    [Test]
    procedure CR_ON_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_ON_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_ON_MlErr');
    end;
    [Test]
    procedure Bare_ON_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Bare_ON_MlErr');
    end;
    [Test]
    procedure Try_OE_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); if TryCall_Try_OE_MlErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_MlErr');
    end;
    [Test]
    procedure CR_OE_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OE_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OE_MlErr');
    end;
    [Test]
    procedure Bare_OE_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); P.OpenEdit(); S('ret', 'ok'); R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Bare_OE_MlErr');
    end;
    [Test]
    procedure Try_OV_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); if TryCall_Try_OV_MlErr(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_MlErr');
    end;
    [Test]
    procedure CR_OV_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_OV_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_OV_MlErr');
    end;
    [Test]
    procedure Bare_OV_MlErr()
    var P: TestPage "P6A MlErr";
    begin
        Clean(); P.OpenView(); S('ret', 'ok'); R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Bare_OV_MlErr');
    end;
    [Test]
    procedure Try_TR_MlErr()
    var Pg: Page "P6A MlErr"; P: TestPage "P6A MlErr";
    begin
        Clean(); if TryCall_Try_TR_MlErr(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_MlErr');
    end;
    [Test]
    procedure CR_TR_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_TR_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'CR_TR_MlErr');
    end;
    [Test]
    procedure Bare_TR_MlErr()
    var Pg: Page "P6A MlErr"; P: TestPage "P6A MlErr";
    begin
        Clean(); P.Trap(); Pg.Run(); S('ret', 'ok'); R_MlErr(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;n=1;', Log.Get(), 'Bare_TR_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure Try_MH_MlErr()
    var Pg: Page "P6A MlErr";
    begin
        Clean(); if TryCall_Try_MH_MlErr(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure CR_MH_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;in=ok;ret=true;n=1;', Log.Get(), 'CR_MH_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure Bare_MH_MlErr()
    var Pg: Page "P6A MlErr";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=No;ret=ok;n=1;', Log.Get(), 'Bare_MH_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure Try_AC_MlErr()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_MlErr(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure CR_AC_MlErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_MlErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=Yes;in=ok;ret=true;n=1;', Log.Get(), 'CR_AC_MlErr');
    end;
    [Test]
    [HandlerFunctions('H_MlErr')]
    procedure Bare_AC_MlErr()
    var L: TestPage "P6A Launch";
    begin
        Clean(); L.OpenEdit(); L.GoMlErr.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlErr;no=;name=;nameE=Yes;ret=ok;n=1;', Log.Get(), 'Bare_AC_MlErr');
    end;
    [Test]
    procedure Ae_ON_MlTf()
    var P: TestPage "P6A MlTf";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_MlTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_MlTf');
    end;
    [Test]
    procedure Ae_OE_MlTf()
    var P: TestPage "P6A MlTf";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_MlTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_MlTf');
    end;
    [Test]
    procedure Ae_OV_MlTf()
    var P: TestPage "P6A MlTf";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_MlTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_MlTf');
    end;
    [Test]
    procedure Ae_TR_MlTf()
    var Pg: Page "P6A MlTf"; P: TestPage "P6A MlTf";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_MlTf(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_MlTf');
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure Try_MH_MlTf()
    var Pg: Page "P6A MlTf"; P6Used: Page "P6A MlTf";
    begin
        Clean(); if TryCall_Try_MH_MlTf(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Try_MH_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure Ae_MH_MlTf()
    var Pg: Page "P6A MlTf"; P6Used: Page "P6A MlTf";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'Ae_MH_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure CR_MH_MlTf()
    
    var P6Used: Page "P6A MlTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_MH_MlTf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=HASTOCLOSE;code=ClientPageAbort:FormAbort;n=1;', Log.Get(), 'CR_MH_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure Try_AC_MlTf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A MlTf";
    begin
        Clean(); if TryCall_Try_AC_MlTf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_AC_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure Ae_AC_MlTf()
    var L: TestPage "P6A Launch"; P6Used: Page "P6A MlTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoMlTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_AC_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_MlTf')]
    procedure CR_AC_MlTf()
    
    var P6Used: Page "P6A MlTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6A CR CR_AC_MlTf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_AC_MlTf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure Try_ON_MlNone()
    var P: TestPage "P6A MlNone";
    begin
        Clean(); if TryCall_Try_ON_MlNone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlNone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_ON_MlNone');
    end;
    [Test]
    procedure Try_OE_MlNone()
    var P: TestPage "P6A MlNone";
    begin
        Clean(); if TryCall_Try_OE_MlNone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlNone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OE_MlNone');
    end;
    [Test]
    procedure Try_OV_MlNone()
    var P: TestPage "P6A MlNone";
    begin
        Clean(); if TryCall_Try_OV_MlNone(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlNone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_OV_MlNone');
    end;
    [Test]
    procedure Try_TR_MlNone()
    var Pg: Page "P6A MlNone"; P: TestPage "P6A MlNone";
    begin
        Clean(); if TryCall_Try_TR_MlNone(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_MlNone(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=No;n=1;', Log.Get(), 'Try_TR_MlNone');
    end;
    [Test]
    [HandlerFunctions('H_MlNone')]
    procedure Try_MH_MlNone()
    var Pg: Page "P6A MlNone";
    begin
        Clean(); if TryCall_Try_MH_MlNone(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=No;ret=true;n=1;', Log.Get(), 'Try_MH_MlNone');
    end;
    [Test]
    [HandlerFunctions('H_MlNone')]
    procedure Try_AC_MlNone()
    var L: TestPage "P6A Launch";
    begin
        Clean(); if TryCall_Try_AC_MlNone(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Ml MlNone;no=;name=;nameE=Yes;ret=true;n=1;', Log.Get(), 'Try_AC_MlNone');
    end;

    local procedure P6Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    local procedure R_AFerr(var P: TestPage "P6A AFerr") begin S('n0', Cnt.Get()); if not Tpe_AFerr(P) then E('pe'); if not Tcap_AFerr(P) then E('cap'); if not Tno_AFerr(P) then E('no'); if not Tname_AFerr(P) then E('name'); if not TnameE_AFerr(P) then E('nameE'); end;
    local procedure R_AEval(var P: TestPage "P6A AEval") begin S('n0', Cnt.Get()); if not Tpe_AEval(P) then E('pe'); if not Tcap_AEval(P) then E('cap'); if not Tno_AEval(P) then E('no'); if not Tname_AEval(P) then E('name'); if not TnameE_AEval(P) then E('nameE'); end;
    local procedure R_AOvf(var P: TestPage "P6A AOvf") begin S('n0', Cnt.Get()); if not Tpe_AOvf(P) then E('pe'); if not Tcap_AOvf(P) then E('cap'); if not Tno_AOvf(P) then E('no'); if not Tname_AOvf(P) then E('name'); if not TnameE_AOvf(P) then E('nameE'); end;
    local procedure R_AArr(var P: TestPage "P6A AArr") begin S('n0', Cnt.Get()); if not Tpe_AArr(P) then E('pe'); if not Tcap_AArr(P) then E('cap'); if not Tno_AArr(P) then E('no'); if not Tname_AArr(P) then E('name'); if not TnameE_AArr(P) then E('nameE'); end;
    local procedure R_AVal(var P: TestPage "P6A AVal") begin S('n0', Cnt.Get()); if not Tpe_AVal(P) then E('pe'); if not Tcap_AVal(P) then E('cap'); if not Tno_AVal(P) then E('no'); if not Tname_AVal(P) then E('name'); if not TnameE_AVal(P) then E('nameE'); end;
    local procedure R_AGet(var P: TestPage "P6A AGet") begin S('n0', Cnt.Get()); if not Tpe_AGet(P) then E('pe'); if not Tcap_AGet(P) then E('cap'); if not Tno_AGet(P) then E('no'); if not Tname_AGet(P) then E('name'); if not TnameE_AGet(P) then E('nameE'); end;
    local procedure R_ATf(var P: TestPage "P6A ATf") begin S('n0', Cnt.Get()); if not Tpe_ATf(P) then E('pe'); if not Tcap_ATf(P) then E('cap'); if not Tno_ATf(P) then E('no'); if not Tname_ATf(P) then E('name'); if not TnameE_ATf(P) then E('nameE'); end;
    local procedure R_AErr(var P: TestPage "P6A AErr") begin S('n0', Cnt.Get()); if not Tpe_AErr(P) then E('pe'); if not Tcap_AErr(P) then E('cap'); if not Tno_AErr(P) then E('no'); if not Tname_AErr(P) then E('name'); if not TnameE_AErr(P) then E('nameE'); end;
    local procedure R_AEmpty(var P: TestPage "P6A AEmpty") begin S('n0', Cnt.Get()); if not Tpe_AEmpty(P) then E('pe'); if not Tcap_AEmpty(P) then E('cap'); if not Tno_AEmpty(P) then E('no'); if not Tname_AEmpty(P) then E('name'); if not TnameE_AEmpty(P) then E('nameE'); end;
    local procedure R_AInfo(var P: TestPage "P6A AInfo") begin S('n0', Cnt.Get()); if not Tpe_AInfo(P) then E('pe'); if not Tcap_AInfo(P) then E('cap'); if not Tno_AInfo(P) then E('no'); if not Tname_AInfo(P) then E('name'); if not TnameE_AInfo(P) then E('nameE'); end;
    local procedure R_ANone(var P: TestPage "P6A ANone") begin S('n0', Cnt.Get()); if not Tpe_ANone(P) then E('pe'); if not Tcap_ANone(P) then E('cap'); if not Tno_ANone(P) then E('no'); if not Tname_ANone(P) then E('name'); if not TnameE_ANone(P) then E('nameE'); end;
    local procedure R_MlErr(var P: TestPage "P6A MlErr") begin S('n0', Cnt.Get()); if not Tpe_MlErr(P) then E('pe'); if not Tcap_MlErr(P) then E('cap'); if not Tno_MlErr(P) then E('no'); if not Tname_MlErr(P) then E('name'); if not TnameE_MlErr(P) then E('nameE'); end;
    local procedure R_MlTf(var P: TestPage "P6A MlTf") begin S('n0', Cnt.Get()); if not Tpe_MlTf(P) then E('pe'); if not Tcap_MlTf(P) then E('cap'); if not Tno_MlTf(P) then E('no'); if not Tname_MlTf(P) then E('name'); if not TnameE_MlTf(P) then E('nameE'); end;
    local procedure R_MlNone(var P: TestPage "P6A MlNone") begin S('n0', Cnt.Get()); if not Tpe_MlNone(P) then E('pe'); if not Tcap_MlNone(P) then E('cap'); if not Tno_MlNone(P) then E('no'); if not Tname_MlNone(P) then E('name'); if not TnameE_MlNone(P) then E('nameE'); end;
    [TryFunction] local procedure TryCall_Try_ON_AFerr(var P: TestPage "P6A AFerr") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AFerr(var P: TestPage "P6A AFerr") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AFerr(var P: TestPage "P6A AFerr") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AFerr(var Pg: Page "P6A AFerr"; var P: TestPage "P6A AFerr") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AFerr(var P: TestPage "P6A AFerr") begin S('h', 'M'); R_AFerr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AFerr(var Pg: Page "P6A AFerr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AFerr(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAFerr.Invoke(); end;
    [ModalPageHandler] procedure H_AIns(var P: TestPage "P6A AIns") begin S('h', 'M'); R_AIns(P);  end;
    [TryFunction] local procedure TryCall_Try_ON_AEval(var P: TestPage "P6A AEval") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AEval(var P: TestPage "P6A AEval") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AEval(var P: TestPage "P6A AEval") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AEval(var Pg: Page "P6A AEval"; var P: TestPage "P6A AEval") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AEval(var P: TestPage "P6A AEval") begin S('h', 'M'); R_AEval(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AEval(var Pg: Page "P6A AEval") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AEval(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAEval.Invoke(); end;
    [ModalPageHandler] procedure H_AOvf(var P: TestPage "P6A AOvf") begin S('h', 'M'); R_AOvf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AOvf(var Pg: Page "P6A AOvf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AOvf(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAOvf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AArr(var P: TestPage "P6A AArr") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AArr(var P: TestPage "P6A AArr") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AArr(var P: TestPage "P6A AArr") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AArr(var Pg: Page "P6A AArr"; var P: TestPage "P6A AArr") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AArr(var P: TestPage "P6A AArr") begin S('h', 'M'); R_AArr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AArr(var Pg: Page "P6A AArr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AArr(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAArr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AVal(var P: TestPage "P6A AVal") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AVal(var P: TestPage "P6A AVal") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AVal(var P: TestPage "P6A AVal") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AVal(var Pg: Page "P6A AVal"; var P: TestPage "P6A AVal") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AVal(var P: TestPage "P6A AVal") begin S('h', 'M'); R_AVal(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AVal(var Pg: Page "P6A AVal") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AVal(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAVal.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AGet(var P: TestPage "P6A AGet") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AGet(var P: TestPage "P6A AGet") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AGet(var P: TestPage "P6A AGet") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AGet(var Pg: Page "P6A AGet"; var P: TestPage "P6A AGet") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AGet(var P: TestPage "P6A AGet") begin S('h', 'M'); R_AGet(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AGet(var Pg: Page "P6A AGet") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AGet(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAGet.Invoke(); end;
    [ModalPageHandler] procedure H_ATf(var P: TestPage "P6A ATf") begin S('h', 'M'); R_ATf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_ATf(var Pg: Page "P6A ATf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_ATf(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoATf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AErr(var P: TestPage "P6A AErr") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AErr(var P: TestPage "P6A AErr") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AErr(var P: TestPage "P6A AErr") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AErr(var Pg: Page "P6A AErr"; var P: TestPage "P6A AErr") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AErr(var P: TestPage "P6A AErr") begin S('h', 'M'); R_AErr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AErr(var Pg: Page "P6A AErr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AErr(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AEmpty(var P: TestPage "P6A AEmpty") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AEmpty(var P: TestPage "P6A AEmpty") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AEmpty(var P: TestPage "P6A AEmpty") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AEmpty(var Pg: Page "P6A AEmpty"; var P: TestPage "P6A AEmpty") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AEmpty(var P: TestPage "P6A AEmpty") begin S('h', 'M'); R_AEmpty(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AEmpty(var Pg: Page "P6A AEmpty") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AEmpty(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAEmpty.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_AInfo(var P: TestPage "P6A AInfo") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AInfo(var P: TestPage "P6A AInfo") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AInfo(var P: TestPage "P6A AInfo") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AInfo(var Pg: Page "P6A AInfo"; var P: TestPage "P6A AInfo") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AInfo(var P: TestPage "P6A AInfo") begin S('h', 'M'); R_AInfo(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AInfo(var Pg: Page "P6A AInfo") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AInfo(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoAInfo.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_ANone(var P: TestPage "P6A ANone") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_ANone(var P: TestPage "P6A ANone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_ANone(var P: TestPage "P6A ANone") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_ANone(var Pg: Page "P6A ANone"; var P: TestPage "P6A ANone") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_ANone(var P: TestPage "P6A ANone") begin S('h', 'M'); R_ANone(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_ANone(var Pg: Page "P6A ANone") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_ANone(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoANone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_MlErr(var P: TestPage "P6A MlErr") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_MlErr(var P: TestPage "P6A MlErr") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_MlErr(var P: TestPage "P6A MlErr") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_MlErr(var Pg: Page "P6A MlErr"; var P: TestPage "P6A MlErr") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_MlErr(var P: TestPage "P6A MlErr") begin S('h', 'M'); R_MlErr(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_MlErr(var Pg: Page "P6A MlErr") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_MlErr(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoMlErr.Invoke(); end;
    [ModalPageHandler] procedure H_MlTf(var P: TestPage "P6A MlTf") begin S('h', 'M'); R_MlTf(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_MlTf(var Pg: Page "P6A MlTf") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_MlTf(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoMlTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_ON_MlNone(var P: TestPage "P6A MlNone") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_MlNone(var P: TestPage "P6A MlNone") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_MlNone(var P: TestPage "P6A MlNone") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_MlNone(var Pg: Page "P6A MlNone"; var P: TestPage "P6A MlNone") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_MlNone(var P: TestPage "P6A MlNone") begin S('h', 'M'); R_MlNone(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_MlNone(var Pg: Page "P6A MlNone") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_MlNone(var L: TestPage "P6A Launch") begin L.OpenEdit(); L.GoMlNone.Invoke(); end;

    [TryFunction] local procedure Tpe_AFerr(var P: TestPage "P6A AFerr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AFerr(var P: TestPage "P6A AFerr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AFerr(var P: TestPage "P6A AFerr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AFerr(var P: TestPage "P6A AFerr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AFerr(var P: TestPage "P6A AFerr") begin S('nameE', P.NameF.Editable()); end;
    local procedure R_AIns(var P: TestPage "P6A AIns") begin S('n0', Cnt.Get()); if not Tpe_AIns(P) then E('pe'); if not Tcap_AIns(P) then E('cap'); if not Tno_AIns(P) then E('no'); if not Tname_AIns(P) then E('name'); if not TnameE_AIns(P) then E('nameE'); end;
    [TryFunction] local procedure Tpe_AEval(var P: TestPage "P6A AEval") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AEval(var P: TestPage "P6A AEval") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AEval(var P: TestPage "P6A AEval") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AEval(var P: TestPage "P6A AEval") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AEval(var P: TestPage "P6A AEval") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AOvf(var P: TestPage "P6A AOvf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AOvf(var P: TestPage "P6A AOvf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AOvf(var P: TestPage "P6A AOvf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AOvf(var P: TestPage "P6A AOvf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AOvf(var P: TestPage "P6A AOvf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AArr(var P: TestPage "P6A AArr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AArr(var P: TestPage "P6A AArr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AArr(var P: TestPage "P6A AArr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AArr(var P: TestPage "P6A AArr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AArr(var P: TestPage "P6A AArr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AVal(var P: TestPage "P6A AVal") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AVal(var P: TestPage "P6A AVal") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AVal(var P: TestPage "P6A AVal") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AVal(var P: TestPage "P6A AVal") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AVal(var P: TestPage "P6A AVal") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AGet(var P: TestPage "P6A AGet") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AGet(var P: TestPage "P6A AGet") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AGet(var P: TestPage "P6A AGet") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AGet(var P: TestPage "P6A AGet") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AGet(var P: TestPage "P6A AGet") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ATf(var P: TestPage "P6A ATf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ATf(var P: TestPage "P6A ATf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ATf(var P: TestPage "P6A ATf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ATf(var P: TestPage "P6A ATf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ATf(var P: TestPage "P6A ATf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AErr(var P: TestPage "P6A AErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AErr(var P: TestPage "P6A AErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AErr(var P: TestPage "P6A AErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AErr(var P: TestPage "P6A AErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AErr(var P: TestPage "P6A AErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AEmpty(var P: TestPage "P6A AEmpty") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AEmpty(var P: TestPage "P6A AEmpty") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AEmpty(var P: TestPage "P6A AEmpty") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AEmpty(var P: TestPage "P6A AEmpty") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AEmpty(var P: TestPage "P6A AEmpty") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AInfo(var P: TestPage "P6A AInfo") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AInfo(var P: TestPage "P6A AInfo") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AInfo(var P: TestPage "P6A AInfo") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AInfo(var P: TestPage "P6A AInfo") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AInfo(var P: TestPage "P6A AInfo") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_ANone(var P: TestPage "P6A ANone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_ANone(var P: TestPage "P6A ANone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_ANone(var P: TestPage "P6A ANone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_ANone(var P: TestPage "P6A ANone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_ANone(var P: TestPage "P6A ANone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_MlErr(var P: TestPage "P6A MlErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_MlErr(var P: TestPage "P6A MlErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_MlErr(var P: TestPage "P6A MlErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_MlErr(var P: TestPage "P6A MlErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_MlErr(var P: TestPage "P6A MlErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_MlTf(var P: TestPage "P6A MlTf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_MlTf(var P: TestPage "P6A MlTf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_MlTf(var P: TestPage "P6A MlTf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_MlTf(var P: TestPage "P6A MlTf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_MlTf(var P: TestPage "P6A MlTf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_MlNone(var P: TestPage "P6A MlNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_MlNone(var P: TestPage "P6A MlNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_MlNone(var P: TestPage "P6A MlNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_MlNone(var P: TestPage "P6A MlNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_MlNone(var P: TestPage "P6A MlNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AIns(var P: TestPage "P6A AIns") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AIns(var P: TestPage "P6A AIns") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AIns(var P: TestPage "P6A AIns") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AIns(var P: TestPage "P6A AIns") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AIns(var P: TestPage "P6A AIns") begin S('nameE', P.NameF.Editable()); end;
    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
