// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): a create action with a repeater, RunPageLink and RunPageOnRec. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77093 "P6C Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77094 "P6C Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
page 77025 "P6C RepNone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap RepNone';
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add();  end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77026 "P6C DlgNone"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap DlgNone';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add();  end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77027 "P6C RepErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap RepErr';
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77028 "P6C DlgErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap DlgErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77029 "P6C RepGet"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap RepGet';
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other.Get('NOPE'); end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77030 "P6C DlgGet"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap DlgGet';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other.Get('NOPE'); end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77031 "P6C RepTf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap RepTf';
    
    layout { area(Content) { repeater(Rep) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P6C Count"; 
}
page 77032 "P6C DlgTf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap DlgTf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P6C Count"; 
}
codeunit 77095 "P6C CR CR_Link_Err" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77096 "P6C CR CR_Plain_Err" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.PlainErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77097 "P6C CR CR_LinkRows_Err" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77098 "P6C CR CR_OnRecEmpty_Err" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77099 "P6C CR CR_OnRecRows_Err" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77100 "P6C CR CR_Rep_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.RepGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77101 "P6C CR CR_Link_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77102 "P6C CR CR_Plain_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.PlainGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77103 "P6C CR CR_LinkRep_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkRepGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77104 "P6C CR CR_RepRows_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.RepGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77105 "P6C CR CR_LinkRows_Get" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77106 "P6C CR CR_OnRecEmpty_Get" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77107 "P6C CR CR_OnRecRows_Get" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77108 "P6C CR CR_OnRecRepEmpty_Get" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecRepGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77109 "P6C CR CR_OnRecRepRows_Get" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecRepGet.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77110 "P6C CR CR_Rep_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.RepTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77111 "P6C CR CR_Link_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77112 "P6C CR CR_Plain_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.PlainTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77113 "P6C CR CR_LinkRep_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkRepTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77114 "P6C CR CR_RepRows_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.RepTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77115 "P6C CR CR_LinkRows_Tf" { trigger OnRun() var L: TestPage "P6C Launch"; begin L.OpenEdit(); L.LinkTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77116 "P6C CR CR_OnRecEmpty_Tf" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77117 "P6C CR CR_OnRecRows_Tf" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77118 "P6C CR CR_OnRecRepEmpty_Tf" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecRepTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
codeunit 77119 "P6C CR CR_OnRecRepRows_Tf" { trigger OnRun() var L: TestPage "P6C HostRec"; begin L.OpenEdit(); L.OnRecRepTf.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6C Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6C Count"; }
page 77033 "P6C Launch" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(RepNone) { ApplicationArea = All; RunObject = page "P6C RepNone"; RunPageMode = Create; } action(LinkNone) { ApplicationArea = All; RunObject = page "P6C DlgNone"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(PlainNone) { ApplicationArea = All; RunObject = page "P6C DlgNone"; RunPageMode = Create; } action(LinkRepNone) { ApplicationArea = All; RunObject = page "P6C RepNone"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(RepErr) { ApplicationArea = All; RunObject = page "P6C RepErr"; RunPageMode = Create; } action(LinkErr) { ApplicationArea = All; RunObject = page "P6C DlgErr"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(PlainErr) { ApplicationArea = All; RunObject = page "P6C DlgErr"; RunPageMode = Create; } action(LinkRepErr) { ApplicationArea = All; RunObject = page "P6C RepErr"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(RepGet) { ApplicationArea = All; RunObject = page "P6C RepGet"; RunPageMode = Create; } action(LinkGet) { ApplicationArea = All; RunObject = page "P6C DlgGet"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(PlainGet) { ApplicationArea = All; RunObject = page "P6C DlgGet"; RunPageMode = Create; } action(LinkRepGet) { ApplicationArea = All; RunObject = page "P6C RepGet"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(RepTf) { ApplicationArea = All; RunObject = page "P6C RepTf"; RunPageMode = Create; } action(LinkTf) { ApplicationArea = All; RunObject = page "P6C DlgTf"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } action(PlainTf) { ApplicationArea = All; RunObject = page "P6C DlgTf"; RunPageMode = Create; } action(LinkRepTf) { ApplicationArea = All; RunObject = page "P6C RepTf"; RunPageMode = Create; RunPageLink = "No." = const('ZZZ'); } } } var X: Integer; }
page 77034 "P6C HostRec" { PageType = Card; ApplicationArea = All; SourceTable = "P6 Row"; layout { area(Content) { group(G) { field("No."; Rec."No.") { ApplicationArea = All; } } } } actions { area(Processing) { action(OnRecNone) { ApplicationArea = All; RunObject = page "P6C DlgNone"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecRepNone) { ApplicationArea = All; RunObject = page "P6C RepNone"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecErr) { ApplicationArea = All; RunObject = page "P6C DlgErr"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecRepErr) { ApplicationArea = All; RunObject = page "P6C RepErr"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecGet) { ApplicationArea = All; RunObject = page "P6C DlgGet"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecRepGet) { ApplicationArea = All; RunObject = page "P6C RepGet"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecTf) { ApplicationArea = All; RunObject = page "P6C DlgTf"; RunPageMode = Create; RunPageOnRec = true; } action(OnRecRepTf) { ApplicationArea = All; RunObject = page "P6C RepTf"; RunPageMode = Create; RunPageOnRec = true; } } }  }
codeunit 77120 "P6C Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P6C Log"; Cnt: Codeunit "P6C Count";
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
    [HandlerFunctions('H_RepNone')]
    procedure Try_Rep_None()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Rep_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap RepNone;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_Rep_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgNone')]
    procedure Try_Link_None()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Link_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgNone - ZZZ;no=ZZZ;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_Link_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgNone')]
    procedure Try_Plain_None()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Plain_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_Plain_None');
    end;
    [Test]
    [HandlerFunctions('H_RepNone')]
    procedure Try_LinkRep_None()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_LinkRep_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap RepNone - ZZZ;no=ZZZ;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_LinkRep_None');
    end;
    [Test]
    [HandlerFunctions('H_RepNone')]
    procedure Try_RepRows_None()
    var L: TestPage "P6C Launch";
    begin
        Init(); if TryCall_Try_RepRows_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap RepNone;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_RepRows_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgNone')]
    procedure Try_LinkRows_None()
    var L: TestPage "P6C Launch";
    begin
        Init(); if TryCall_Try_LinkRows_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgNone - ZZZ;no=ZZZ;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_LinkRows_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgNone')]
    procedure Try_OnRecEmpty_None()
    var L: TestPage "P6C HostRec";
    begin
        Clean(); if TryCall_Try_OnRecEmpty_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecEmpty_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgNone')]
    procedure Try_OnRecRows_None()
    var L: TestPage "P6C HostRec";
    begin
        Init(); if TryCall_Try_OnRecRows_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgNone;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecRows_None');
    end;
    [Test]
    [HandlerFunctions('H_RepNone')]
    procedure Try_OnRecRepEmpty_None()
    var L: TestPage "P6C HostRec";
    begin
        Clean(); if TryCall_Try_OnRecRepEmpty_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap RepNone;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecRepEmpty_None');
    end;
    [Test]
    [HandlerFunctions('H_RepNone')]
    procedure Try_OnRecRepRows_None()
    var L: TestPage "P6C HostRec";
    begin
        Init(); if TryCall_Try_OnRecRepRows_None(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap RepNone;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecRepRows_None');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure Try_Link_Err()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Link_Err(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_Link_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure CR_Link_Err()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Link_Err") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=1;', Log.Get(), 'CR_Link_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure Try_Plain_Err()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Plain_Err(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_Plain_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure CR_Plain_Err()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Plain_Err") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=1;', Log.Get(), 'CR_Plain_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure Try_LinkRows_Err()
    var L: TestPage "P6C Launch";
    begin
        Init(); if TryCall_Try_LinkRows_Err(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_LinkRows_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure CR_LinkRows_Err()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_LinkRows_Err") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=1;', Log.Get(), 'CR_LinkRows_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure Try_OnRecEmpty_Err()
    var L: TestPage "P6C HostRec";
    begin
        Clean(); if TryCall_Try_OnRecEmpty_Err(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecEmpty_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure CR_OnRecEmpty_Err()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecEmpty_Err") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=1;', Log.Get(), 'CR_OnRecEmpty_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure Try_OnRecRows_Err()
    var L: TestPage "P6C HostRec";
    begin
        Init(); if TryCall_Try_OnRecRows_Err(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=1;', Log.Get(), 'Try_OnRecRows_Err');
    end;
    [Test]
    [HandlerFunctions('H_DlgErr')]
    procedure CR_OnRecRows_Err()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRows_Err") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DlgErr;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=1;', Log.Get(), 'CR_OnRecRows_Err');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure Try_Rep_Get()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Rep_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_Rep_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure CR_Rep_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Rep_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_Rep_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure Try_Link_Get()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Link_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_Link_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure CR_Link_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Link_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_Link_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure Try_Plain_Get()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_Plain_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_Plain_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure CR_Plain_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Plain_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_Plain_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure Try_LinkRep_Get()
    var L: TestPage "P6C Launch";
    begin
        Clean(); if TryCall_Try_LinkRep_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_LinkRep_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure CR_LinkRep_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_LinkRep_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_LinkRep_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure Try_RepRows_Get()
    var L: TestPage "P6C Launch";
    begin
        Init(); if TryCall_Try_RepRows_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=2;', Log.Get(), 'Try_RepRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure CR_RepRows_Get()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_RepRows_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_RepRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure Try_LinkRows_Get()
    var L: TestPage "P6C Launch";
    begin
        Init(); if TryCall_Try_LinkRows_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=2;', Log.Get(), 'Try_LinkRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure CR_LinkRows_Get()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_LinkRows_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_LinkRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure Try_OnRecEmpty_Get()
    var L: TestPage "P6C HostRec";
    begin
        Clean(); if TryCall_Try_OnRecEmpty_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_OnRecEmpty_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure CR_OnRecEmpty_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecEmpty_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_OnRecEmpty_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure Try_OnRecRows_Get()
    var L: TestPage "P6C HostRec";
    begin
        Init(); if TryCall_Try_OnRecRows_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=2;', Log.Get(), 'Try_OnRecRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_DlgGet')]
    procedure CR_OnRecRows_Get()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRows_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap DlgGet;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_OnRecRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure Try_OnRecRepEmpty_Get()
    var L: TestPage "P6C HostRec";
    begin
        Clean(); if TryCall_Try_OnRecRepEmpty_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;ret=true;n=2;', Log.Get(), 'Try_OnRecRepEmpty_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure CR_OnRecRepEmpty_Get()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRepEmpty_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=0;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_OnRecRepEmpty_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure Try_OnRecRepRows_Get()
    var L: TestPage "P6C HostRec";
    begin
        Init(); if TryCall_Try_OnRecRepRows_Get(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=2;h2=;ret=true;n=2;', Log.Get(), 'Try_OnRecRepRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepGet')]
    procedure CR_OnRecRepRows_Get()
    
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRepRows_Get") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=2;pe=Yes;cap=Cap RepGet;no=;name=;nameE=Yes;rows=2;h2=;in=ok;ret=true;n=2;', Log.Get(), 'CR_OnRecRepRows_Get');
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Try_Rep_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Clean(); if TryCall_Try_Rep_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_Rep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Ae_Rep_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.RepTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_Rep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure CR_Rep_Tf()
    
    var P6Used: Page "P6C RepTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Rep_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_Rep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Try_Link_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); if TryCall_Try_Link_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_Link_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Ae_Link_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.LinkTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_Link_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure CR_Link_Tf()
    
    var P6Used: Page "P6C DlgTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Link_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_Link_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Try_Plain_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); if TryCall_Try_Plain_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_Plain_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Ae_Plain_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.PlainTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_Plain_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure CR_Plain_Tf()
    
    var P6Used: Page "P6C DlgTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_Plain_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_Plain_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Try_LinkRep_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Clean(); if TryCall_Try_LinkRep_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_LinkRep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Ae_LinkRep_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.LinkRepTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_LinkRep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure CR_LinkRep_Tf()
    
    var P6Used: Page "P6C RepTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_LinkRep_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_LinkRep_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Try_RepRows_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Init(); if TryCall_Try_RepRows_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_RepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Ae_RepRows_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C RepTf";
    begin
        Init(); L.OpenEdit(); asserterror L.RepTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_RepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure CR_RepRows_Tf()
    
    var P6Used: Page "P6C RepTf";
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_RepRows_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_RepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Try_LinkRows_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Init(); if TryCall_Try_LinkRows_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_LinkRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Ae_LinkRows_Tf()
    var L: TestPage "P6C Launch"; P6Used: Page "P6C DlgTf";
    begin
        Init(); L.OpenEdit(); asserterror L.LinkTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_LinkRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure CR_LinkRows_Tf()
    
    var P6Used: Page "P6C DlgTf";
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_LinkRows_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=ZZZ. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_LinkRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Try_OnRecEmpty_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); if TryCall_Try_OnRecEmpty_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_OnRecEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Ae_OnRecEmpty_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C DlgTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.OnRecTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_OnRecEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure CR_OnRecEmpty_Tf()
    
    var P6Used: Page "P6C DlgTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecEmpty_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_OnRecEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Try_OnRecRows_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C DlgTf";
    begin
        Init(); if TryCall_Try_OnRecRows_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_OnRecRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure Ae_OnRecRows_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C DlgTf";
    begin
        Init(); L.OpenEdit(); asserterror L.OnRecTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_OnRecRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_DlgTf')]
    procedure CR_OnRecRows_Tf()
    
    var P6Used: Page "P6C DlgTf";
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRows_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_OnRecRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Try_OnRecRepEmpty_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C RepTf";
    begin
        Clean(); if TryCall_Try_OnRecRepEmpty_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_OnRecRepEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Ae_OnRecRepEmpty_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C RepTf";
    begin
        Clean(); L.OpenEdit(); asserterror L.OnRecRepTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_OnRecRepEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure CR_OnRecRepEmpty_Tf()
    
    var P6Used: Page "P6C RepTf";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRepEmpty_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_OnRecRepEmpty_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Try_OnRecRepRows_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C RepTf";
    begin
        Init(); if TryCall_Try_OnRecRepRows_Tf(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Try_OnRecRepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure Ae_OnRecRepRows_Tf()
    var L: TestPage "P6C HostRec"; P6Used: Page "P6C RepTf";
    begin
        Init(); L.OpenEdit(); asserterror L.OnRecRepTf.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'Ae_OnRecRepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_RepTf')]
    procedure CR_OnRecRepRows_Tf()
    
    var P6Used: Page "P6C RepTf";
    begin
        Init(); if Codeunit.Run(Codeunit::"P6C CR CR_OnRecRepRows_Tf") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:TestField;n=1;', Log.Get(), 'CR_OnRecRepRows_Tf');
        P6Stored(); P6Used.RunModal();
    end;

    local procedure P6Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    [ModalPageHandler] procedure H_RepNone(var P: TestPage "P6C RepNone") begin S('h', 'M'); R_RepNone(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Rep_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepNone.Invoke(); end;
    [ModalPageHandler] procedure H_DlgNone(var P: TestPage "P6C DlgNone") begin S('h', 'M'); R_DlgNone(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Link_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_Plain_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.PlainNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRep_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkRepNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_RepRows_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRows_None(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecEmpty_None(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRows_None(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepEmpty_None(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepNone.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepRows_None(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepNone.Invoke(); end;
    [ModalPageHandler] procedure H_DlgErr(var P: TestPage "P6C DlgErr") begin S('h', 'M'); R_DlgErr(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Link_Err(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_Plain_Err(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.PlainErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRows_Err(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecEmpty_Err(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecErr.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRows_Err(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecErr.Invoke(); end;
    [ModalPageHandler] procedure H_RepGet(var P: TestPage "P6C RepGet") begin S('h', 'M'); R_RepGet(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Rep_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepGet.Invoke(); end;
    [ModalPageHandler] procedure H_DlgGet(var P: TestPage "P6C DlgGet") begin S('h', 'M'); R_DlgGet(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Link_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_Plain_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.PlainGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRep_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkRepGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_RepRows_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRows_Get(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecEmpty_Get(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRows_Get(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepEmpty_Get(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepGet.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepRows_Get(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepGet.Invoke(); end;
    [ModalPageHandler] procedure H_RepTf(var P: TestPage "P6C RepTf") begin S('h', 'M'); R_RepTf(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Rep_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepTf.Invoke(); end;
    [ModalPageHandler] procedure H_DlgTf(var P: TestPage "P6C DlgTf") begin S('h', 'M'); R_DlgTf(P); S('rows', Rows()); S('h2', Rec2()); end;
    [TryFunction] local procedure TryCall_Try_Link_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_Plain_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.PlainTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRep_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkRepTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_RepRows_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.RepTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_LinkRows_Tf(var L: TestPage "P6C Launch") begin L.OpenEdit(); L.LinkTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecEmpty_Tf(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRows_Tf(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepEmpty_Tf(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepTf.Invoke(); end;
    [TryFunction] local procedure TryCall_Try_OnRecRepRows_Tf(var L: TestPage "P6C HostRec") begin L.OpenEdit(); L.OnRecRepTf.Invoke(); end;
    local procedure Rows(): Integer var Row: Record "P6 Row"; begin exit(Row.Count()); end;
    local procedure Rec2(): Text var Row: Record "P6 Row"; begin if Row.Get('') then exit('blankrow'); exit(''); end;

    local procedure R_RepNone(var P: TestPage "P6C RepNone") begin S('n0', Cnt.Get()); if not Tpe_RepNone(P) then E('pe'); if not Tcap_RepNone(P) then E('cap'); if not Tno_RepNone(P) then E('no'); if not Tname_RepNone(P) then E('name'); if not TnameE_RepNone(P) then E('nameE'); end;
    local procedure R_DlgNone(var P: TestPage "P6C DlgNone") begin S('n0', Cnt.Get()); if not Tpe_DlgNone(P) then E('pe'); if not Tcap_DlgNone(P) then E('cap'); if not Tno_DlgNone(P) then E('no'); if not Tname_DlgNone(P) then E('name'); if not TnameE_DlgNone(P) then E('nameE'); end;
    local procedure R_DlgErr(var P: TestPage "P6C DlgErr") begin S('n0', Cnt.Get()); if not Tpe_DlgErr(P) then E('pe'); if not Tcap_DlgErr(P) then E('cap'); if not Tno_DlgErr(P) then E('no'); if not Tname_DlgErr(P) then E('name'); if not TnameE_DlgErr(P) then E('nameE'); end;
    local procedure R_RepGet(var P: TestPage "P6C RepGet") begin S('n0', Cnt.Get()); if not Tpe_RepGet(P) then E('pe'); if not Tcap_RepGet(P) then E('cap'); if not Tno_RepGet(P) then E('no'); if not Tname_RepGet(P) then E('name'); if not TnameE_RepGet(P) then E('nameE'); end;
    local procedure R_DlgGet(var P: TestPage "P6C DlgGet") begin S('n0', Cnt.Get()); if not Tpe_DlgGet(P) then E('pe'); if not Tcap_DlgGet(P) then E('cap'); if not Tno_DlgGet(P) then E('no'); if not Tname_DlgGet(P) then E('name'); if not TnameE_DlgGet(P) then E('nameE'); end;
    local procedure R_RepTf(var P: TestPage "P6C RepTf") begin S('n0', Cnt.Get()); if not Tpe_RepTf(P) then E('pe'); if not Tcap_RepTf(P) then E('cap'); if not Tno_RepTf(P) then E('no'); if not Tname_RepTf(P) then E('name'); if not TnameE_RepTf(P) then E('nameE'); end;
    local procedure R_DlgTf(var P: TestPage "P6C DlgTf") begin S('n0', Cnt.Get()); if not Tpe_DlgTf(P) then E('pe'); if not Tcap_DlgTf(P) then E('cap'); if not Tno_DlgTf(P) then E('no'); if not Tname_DlgTf(P) then E('name'); if not TnameE_DlgTf(P) then E('nameE'); end;
    [TryFunction] local procedure Tpe_RepNone(var P: TestPage "P6C RepNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_RepNone(var P: TestPage "P6C RepNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_RepNone(var P: TestPage "P6C RepNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_RepNone(var P: TestPage "P6C RepNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_RepNone(var P: TestPage "P6C RepNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_DlgNone(var P: TestPage "P6C DlgNone") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgNone(var P: TestPage "P6C DlgNone") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgNone(var P: TestPage "P6C DlgNone") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgNone(var P: TestPage "P6C DlgNone") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_DlgNone(var P: TestPage "P6C DlgNone") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_DlgErr(var P: TestPage "P6C DlgErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgErr(var P: TestPage "P6C DlgErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgErr(var P: TestPage "P6C DlgErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgErr(var P: TestPage "P6C DlgErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_DlgErr(var P: TestPage "P6C DlgErr") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_RepGet(var P: TestPage "P6C RepGet") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_RepGet(var P: TestPage "P6C RepGet") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_RepGet(var P: TestPage "P6C RepGet") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_RepGet(var P: TestPage "P6C RepGet") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_RepGet(var P: TestPage "P6C RepGet") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_DlgGet(var P: TestPage "P6C DlgGet") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgGet(var P: TestPage "P6C DlgGet") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgGet(var P: TestPage "P6C DlgGet") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgGet(var P: TestPage "P6C DlgGet") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_DlgGet(var P: TestPage "P6C DlgGet") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_RepTf(var P: TestPage "P6C RepTf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_RepTf(var P: TestPage "P6C RepTf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_RepTf(var P: TestPage "P6C RepTf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_RepTf(var P: TestPage "P6C RepTf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_RepTf(var P: TestPage "P6C RepTf") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_DlgTf(var P: TestPage "P6C DlgTf") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DlgTf(var P: TestPage "P6C DlgTf") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DlgTf(var P: TestPage "P6C DlgTf") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DlgTf(var P: TestPage "P6C DlgTf") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_DlgTf(var P: TestPage "P6C DlgTf") begin S('nameE', P.NameF.Editable()); end;
    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
