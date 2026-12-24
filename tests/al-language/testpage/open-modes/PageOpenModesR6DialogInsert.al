// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): when a duplicate Insert in OnNewRecord raises. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77069 "P6G Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77070 "P6G Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
page 77016 "P6G AInsRead"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AInsRead';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); Other.Reset(); if Other.FindFirst() then; end;
    var Cnt: Codeunit "P6G Count"; 
}
page 77017 "P6G AInsTrue"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AInsTrue';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(true); end;
    var Cnt: Codeunit "P6G Count"; 
}
page 77018 "P6G AInsErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AInsErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); Error('boom'); end;
    var Cnt: Codeunit "P6G Count"; 
}
codeunit 77071 "P6G CR CR_ON_AInsRead" { trigger OnRun() var P: TestPage "P6G AInsRead"; begin P.OpenNew(); S('in', 'ok'); R_AInsRead(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77072 "P6G CR CR_OE_AInsRead" { trigger OnRun() var P: TestPage "P6G AInsRead"; begin P.OpenEdit(); S('in', 'ok'); R_AInsRead(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77073 "P6G CR CR_OV_AInsRead" { trigger OnRun() var P: TestPage "P6G AInsRead"; begin P.OpenView(); S('in', 'ok'); R_AInsRead(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77074 "P6G CR CR_TR_AInsRead" { trigger OnRun() var Pg: Page "P6G AInsRead"; P: TestPage "P6G AInsRead"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AInsRead(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77075 "P6G CR CR_MH_AInsRead" { trigger OnRun() var Pg: Page "P6G AInsRead"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77076 "P6G CR CR_AC_AInsRead" { trigger OnRun() var L: TestPage "P6G Launch"; begin L.OpenEdit(); L.GoAInsRead.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77077 "P6G CR CR_ON_AInsTrue" { trigger OnRun() var P: TestPage "P6G AInsTrue"; begin P.OpenNew(); S('in', 'ok'); R_AInsTrue(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77078 "P6G CR CR_OE_AInsTrue" { trigger OnRun() var P: TestPage "P6G AInsTrue"; begin P.OpenEdit(); S('in', 'ok'); R_AInsTrue(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77079 "P6G CR CR_OV_AInsTrue" { trigger OnRun() var P: TestPage "P6G AInsTrue"; begin P.OpenView(); S('in', 'ok'); R_AInsTrue(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77080 "P6G CR CR_TR_AInsTrue" { trigger OnRun() var Pg: Page "P6G AInsTrue"; P: TestPage "P6G AInsTrue"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AInsTrue(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77081 "P6G CR CR_MH_AInsTrue" { trigger OnRun() var Pg: Page "P6G AInsTrue"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77082 "P6G CR CR_AC_AInsTrue" { trigger OnRun() var L: TestPage "P6G Launch"; begin L.OpenEdit(); L.GoAInsTrue.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77083 "P6G CR CR_ON_AInsErr" { trigger OnRun() var P: TestPage "P6G AInsErr"; begin P.OpenNew(); S('in', 'ok'); R_AInsErr(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77084 "P6G CR CR_OE_AInsErr" { trigger OnRun() var P: TestPage "P6G AInsErr"; begin P.OpenEdit(); S('in', 'ok'); R_AInsErr(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77085 "P6G CR CR_OV_AInsErr" { trigger OnRun() var P: TestPage "P6G AInsErr"; begin P.OpenView(); S('in', 'ok'); R_AInsErr(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77086 "P6G CR CR_TR_AInsErr" { trigger OnRun() var Pg: Page "P6G AInsErr"; P: TestPage "P6G AInsErr"; begin P.Trap(); Pg.Run(); S('in', 'ok'); R_AInsErr(P);  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77087 "P6G CR CR_MH_AInsErr" { trigger OnRun() var Pg: Page "P6G AInsErr"; begin Pg.RunModal(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
codeunit 77088 "P6G CR CR_AC_AInsErr" { trigger OnRun() var L: TestPage "P6G Launch"; begin L.OpenEdit(); L.GoAInsErr.Invoke(); S('in', 'ok');  end;
var Sink: Codeunit "P6G Log";
 local procedure S(K: Text; V: Variant) begin Sink.S(K, V); end;
[TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
[TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
[TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
[TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
[TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
local procedure E(K: Text) begin S(K, '!' + GetLastErrorText()); end;
var Cnt: Codeunit "P6G Count"; }
page 77019 "P6G Launch" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoAInsRead) { ApplicationArea = All; RunObject = page "P6G AInsRead"; RunPageMode = Create; } action(GoAInsTrue) { ApplicationArea = All; RunObject = page "P6G AInsTrue"; RunPageMode = Create; } action(GoAInsErr) { ApplicationArea = All; RunObject = page "P6G AInsErr"; RunPageMode = Create; } } } var X: Integer; }
codeunit 77089 "P6G Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P6G Log"; Cnt: Codeunit "P6G Count";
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
    procedure Try_ON_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_ON_AInsRead(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_ON_AInsRead');
    end;
    [Test]
    procedure Ae_ON_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); asserterror P.OpenNew(); S('ret', 'ae'); Readers(); R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_ON_AInsRead');
    end;
    [Test]
    procedure CR_ON_AInsRead()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_ON_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_ON_AInsRead');
    end;
    [Test]
    procedure Try_OE_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_OE_AInsRead(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OE_AInsRead');
    end;
    [Test]
    procedure Ae_OE_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); asserterror P.OpenEdit(); S('ret', 'ae'); Readers(); R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OE_AInsRead');
    end;
    [Test]
    procedure CR_OE_AInsRead()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OE_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OE_AInsRead');
    end;
    [Test]
    procedure Try_OV_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_OV_AInsRead(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_OV_AInsRead');
    end;
    [Test]
    procedure Ae_OV_AInsRead()
    var P: TestPage "P6G AInsRead";
    begin
        Clean(); asserterror P.OpenView(); S('ret', 'ae'); Readers(); R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_OV_AInsRead');
    end;
    [Test]
    procedure CR_OV_AInsRead()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OV_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OV_AInsRead');
    end;
    [Test]
    procedure Try_TR_AInsRead()
    var Pg: Page "P6G AInsRead"; P: TestPage "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_TR_AInsRead(Pg, P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Try_TR_AInsRead');
    end;
    [Test]
    procedure Ae_TR_AInsRead()
    var Pg: Page "P6G AInsRead"; P: TestPage "P6G AInsRead";
    begin
        Clean(); P.Trap(); asserterror Pg.Run(); S('ret', 'ae'); Readers(); R_AInsRead(P); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n0=1;pe=!The TestPage is not open.;cap=!The TestPage is not open.;no=!The TestPage is not open.;name=!The TestPage is not open.;nameE=!The TestPage is not open.;n=1;', Log.Get(), 'Ae_TR_AInsRead');
    end;
    [Test]
    procedure CR_TR_AInsRead()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_TR_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_TR_AInsRead');
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Try_MH_AInsRead()
    var Pg: Page "P6G AInsRead"; P6Used: Page "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_MH_AInsRead(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'Try_MH_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Ae_MH_AInsRead()
    var Pg: Page "P6G AInsRead"; P6Used: Page "P6G AInsRead";
    begin
        Clean(); asserterror Pg.RunModal(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'Ae_MH_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure CR_MH_AInsRead()
    
    var P6Used: Page "P6G AInsRead";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_MH_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_MH_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Try_AC_AInsRead()
    var L: TestPage "P6G Launch"; P6Used: Page "P6G AInsRead";
    begin
        Clean(); if TryCall_Try_AC_AInsRead(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSideDuplicateKey;n=1;', Log.Get(), 'Try_AC_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure Ae_AC_AInsRead()
    var L: TestPage "P6G Launch"; P6Used: Page "P6G AInsRead";
    begin
        Clean(); L.OpenEdit(); asserterror L.GoAInsRead.Invoke(); S('ret', 'ae'); Readers(); 
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ae;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSideDuplicateKey;n=1;', Log.Get(), 'Ae_AC_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    [HandlerFunctions('H_AInsRead')]
    procedure CR_AC_AInsRead()
    
    var P6Used: Page "P6G AInsRead";
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_AC_AInsRead") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=Message not shown because the NavBaseException constructor was used without privacy classification;code=TestWrapped:CSideDuplicateKey;n=1;', Log.Get(), 'CR_AC_AInsRead');
        P6Stored(); P6Used.RunModal();
    end;
    [Test]
    procedure CR_ON_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_ON_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_ON_AInsTrue');
    end;
    [Test]
    procedure CR_OE_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OE_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OE_AInsTrue');
    end;
    [Test]
    procedure CR_OV_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OV_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OV_AInsTrue');
    end;
    [Test]
    procedure CR_TR_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_TR_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_TR_AInsTrue');
    end;
    [Test]
    [HandlerFunctions('H_AInsTrue')]
    procedure CR_MH_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_MH_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=No;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_MH_AInsTrue');
    end;
    [Test]
    [HandlerFunctions('H_AInsTrue')]
    procedure CR_AC_AInsTrue()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_AC_AInsTrue") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInsTrue;no=;name=;nameE=Yes;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_AC_AInsTrue');
    end;
    [Test]
    procedure CR_ON_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_ON_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_ON_AInsErr');
    end;
    [Test]
    procedure CR_OE_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OE_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OE_AInsErr');
    end;
    [Test]
    procedure CR_OV_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_OV_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_OV_AInsErr');
    end;
    [Test]
    procedure CR_TR_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_TR_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('in=ok;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=No;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_TR_AInsErr');
    end;
    [Test]
    [HandlerFunctions('H_AInsErr')]
    procedure CR_MH_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_MH_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=No;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_MH_AInsErr');
    end;
    [Test]
    [HandlerFunctions('H_AInsErr')]
    procedure CR_AC_AInsErr()
    
    begin
        Clean(); if Codeunit.Run(Codeunit::"P6G CR CR_AC_AInsErr") then S('ret', 'true') else begin S('ret', 'false'); Readers(); end;
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap AInsErr;no=;name=;nameE=Yes;in=ok;ret=false;text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';textx=The record in table P6 Aux already exists. Identification fields and values: <redacted>;code=DB:RecordExists;n=1;', Log.Get(), 'CR_AC_AInsErr');
    end;

    local procedure P6Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    local procedure R_AInsRead(var P: TestPage "P6G AInsRead") begin S('n0', Cnt.Get()); if not Tpe_AInsRead(P) then E('pe'); if not Tcap_AInsRead(P) then E('cap'); if not Tno_AInsRead(P) then E('no'); if not Tname_AInsRead(P) then E('name'); if not TnameE_AInsRead(P) then E('nameE'); end;
    [TryFunction] local procedure TryCall_Try_ON_AInsRead(var P: TestPage "P6G AInsRead") begin P.OpenNew(); end;
    [TryFunction] local procedure TryCall_Try_OE_AInsRead(var P: TestPage "P6G AInsRead") begin P.OpenEdit(); end;
    [TryFunction] local procedure TryCall_Try_OV_AInsRead(var P: TestPage "P6G AInsRead") begin P.OpenView(); end;
    [TryFunction] local procedure TryCall_Try_TR_AInsRead(var Pg: Page "P6G AInsRead"; var P: TestPage "P6G AInsRead") begin P.Trap(); Pg.Run(); end;
    [ModalPageHandler] procedure H_AInsRead(var P: TestPage "P6G AInsRead") begin S('h', 'M'); R_AInsRead(P);  end;
    [TryFunction] local procedure TryCall_Try_MH_AInsRead(var Pg: Page "P6G AInsRead") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_Try_AC_AInsRead(var L: TestPage "P6G Launch") begin L.OpenEdit(); L.GoAInsRead.Invoke(); end;
    [ModalPageHandler] procedure H_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('h', 'M'); R_AInsTrue(P);  end;
    [ModalPageHandler] procedure H_AInsErr(var P: TestPage "P6G AInsErr") begin S('h', 'M'); R_AInsErr(P);  end;
    [TryFunction] local procedure Tpe_AInsRead(var P: TestPage "P6G AInsRead") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AInsRead(var P: TestPage "P6G AInsRead") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AInsRead(var P: TestPage "P6G AInsRead") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AInsRead(var P: TestPage "P6G AInsRead") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AInsRead(var P: TestPage "P6G AInsRead") begin S('nameE', P.NameF.Editable()); end;
    local procedure R_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('n0', Cnt.Get()); if not Tpe_AInsTrue(P) then E('pe'); if not Tcap_AInsTrue(P) then E('cap'); if not Tno_AInsTrue(P) then E('no'); if not Tname_AInsTrue(P) then E('name'); if not TnameE_AInsTrue(P) then E('nameE'); end;
    local procedure R_AInsErr(var P: TestPage "P6G AInsErr") begin S('n0', Cnt.Get()); if not Tpe_AInsErr(P) then E('pe'); if not Tcap_AInsErr(P) then E('cap'); if not Tno_AInsErr(P) then E('no'); if not Tname_AInsErr(P) then E('name'); if not TnameE_AInsErr(P) then E('nameE'); end;
    [TryFunction] local procedure Tpe_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AInsTrue(var P: TestPage "P6G AInsTrue") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_AInsErr(var P: TestPage "P6G AInsErr") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_AInsErr(var P: TestPage "P6G AInsErr") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_AInsErr(var P: TestPage "P6G AInsErr") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_AInsErr(var P: TestPage "P6G AInsErr") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_AInsErr(var P: TestPage "P6G AInsErr") begin S('nameE', P.NameF.Editable()); end;
    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
