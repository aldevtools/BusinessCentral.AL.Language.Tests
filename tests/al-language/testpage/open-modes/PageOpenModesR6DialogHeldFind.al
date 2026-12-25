// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): held values by type, OnFindRecord of action routes, an empty dialog without OnNewRecord. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77142 "P6DEF Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77143 "P6DEF Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
page 77042 "P6DEF DKeep"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Typed";
    Caption = 'Cap DKeep';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(FCodeF; Rec.FCode) { ApplicationArea = All; } field(FIntF; Rec.FInt) { ApplicationArea = All; } field(FBigF; Rec.FBig) { ApplicationArea = All; } field(FDecF; Rec.FDec) { ApplicationArea = All; } field(FBoolF; Rec.FBool) { ApplicationArea = All; } field(FDateF; Rec.FDate) { ApplicationArea = All; } field(FTimeF; Rec.FTime) { ApplicationArea = All; } field(FDTF; Rec.FDT) { ApplicationArea = All; } field(FOptF; Rec.FOpt) { ApplicationArea = All; } field(FEnumF; Rec.FEnum) { ApplicationArea = All; } field(FGuidF; Rec.FGuid) { ApplicationArea = All; } field(VEnumF; VEnum) { ApplicationArea = All; } field(VTimeF; VTime) { ApplicationArea = All; } field(VDTF; VDT) { ApplicationArea = All; } field(VGuidF; VGuid) { ApplicationArea = All; } field(VCodeF; VCode) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin VEnum := Enum::"P6 Kind"::Two; VTime := 123000T; VDT := CreateDateTime(20260102D, 123000T); VGuid := '{11111111-2222-3333-4444-555555555555}'; VCode := 'ABC'; Oth := 'OPEN'; end; trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Rec.FCode := 'ABC'; Rec.FInt := 7; Rec.FBig := 9; Rec.FDec := 2.5; Rec.FBool := true; Rec.FDate := 20260102D; Rec.FTime := 123000T; Rec.FDT := CreateDateTime(20260102D, 123000T); Rec.FOpt := Rec.FOpt::Beta; Rec.FEnum := Enum::"P6 Kind"::Two; Rec.FGuid := '{11111111-2222-3333-4444-555555555555}'; Rec.Name := 'WN'; Error('boom'); end;
    var Cnt: Codeunit "P6DEF Count"; VEnum: Enum "P6 Kind"; VTime: Time; VDT: DateTime; VGuid: Guid; VCode: Code[10]; Oth: Text[30];
}
page 77043 "P6DEF DNew"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Typed";
    Caption = 'Cap DNew';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(FCodeF; Rec.FCode) { ApplicationArea = All; } field(FIntF; Rec.FInt) { ApplicationArea = All; } field(FBigF; Rec.FBig) { ApplicationArea = All; } field(FDecF; Rec.FDec) { ApplicationArea = All; } field(FBoolF; Rec.FBool) { ApplicationArea = All; } field(FDateF; Rec.FDate) { ApplicationArea = All; } field(FTimeF; Rec.FTime) { ApplicationArea = All; } field(FDTF; Rec.FDT) { ApplicationArea = All; } field(FOptF; Rec.FOpt) { ApplicationArea = All; } field(FEnumF; Rec.FEnum) { ApplicationArea = All; } field(FGuidF; Rec.FGuid) { ApplicationArea = All; } field(VEnumF; VEnum) { ApplicationArea = All; } field(VTimeF; VTime) { ApplicationArea = All; } field(VDTF; VDT) { ApplicationArea = All; } field(VGuidF; VGuid) { ApplicationArea = All; } field(VCodeF; VCode) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Rec.FCode := 'ABC'; Rec.FInt := 7; Rec.FBig := 9; Rec.FDec := 2.5; Rec.FBool := true; Rec.FDate := 20260102D; Rec.FTime := 123000T; Rec.FDT := CreateDateTime(20260102D, 123000T); Rec.FOpt := Rec.FOpt::Beta; Rec.FEnum := Enum::"P6 Kind"::Two; Rec.FGuid := '{11111111-2222-3333-4444-555555555555}'; Rec.Name := 'WN'; VEnum := Enum::"P6 Kind"::Two; VTime := 123000T; VDT := CreateDateTime(20260102D, 123000T); VGuid := '{11111111-2222-3333-4444-555555555555}'; VCode := 'ABC'; Error('boom'); end;
    var Cnt: Codeunit "P6DEF Count"; VEnum: Enum "P6 Kind"; VTime: Time; VDT: DateTime; VGuid: Guid; VCode: Code[10]; Oth: Text[30];
}
page 77044 "P6DEF DOk"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Typed";
    Caption = 'Cap DOk';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(FCodeF; Rec.FCode) { ApplicationArea = All; } field(FIntF; Rec.FInt) { ApplicationArea = All; } field(FBigF; Rec.FBig) { ApplicationArea = All; } field(FDecF; Rec.FDec) { ApplicationArea = All; } field(FBoolF; Rec.FBool) { ApplicationArea = All; } field(FDateF; Rec.FDate) { ApplicationArea = All; } field(FTimeF; Rec.FTime) { ApplicationArea = All; } field(FDTF; Rec.FDT) { ApplicationArea = All; } field(FOptF; Rec.FOpt) { ApplicationArea = All; } field(FEnumF; Rec.FEnum) { ApplicationArea = All; } field(FGuidF; Rec.FGuid) { ApplicationArea = All; } field(VEnumF; VEnum) { ApplicationArea = All; } field(VTimeF; VTime) { ApplicationArea = All; } field(VDTF; VDT) { ApplicationArea = All; } field(VGuidF; VGuid) { ApplicationArea = All; } field(VCodeF; VCode) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Rec.FCode := 'ABC'; Rec.FInt := 7; Rec.FBig := 9; Rec.FDec := 2.5; Rec.FBool := true; Rec.FDate := 20260102D; Rec.FTime := 123000T; Rec.FDT := CreateDateTime(20260102D, 123000T); Rec.FOpt := Rec.FOpt::Beta; Rec.FEnum := Enum::"P6 Kind"::Two; Rec.FGuid := '{11111111-2222-3333-4444-555555555555}'; Rec.Name := 'WN'; VEnum := Enum::"P6 Kind"::Two; VTime := 123000T; VDT := CreateDateTime(20260102D, 123000T); VGuid := '{11111111-2222-3333-4444-555555555555}'; VCode := 'ABC';  end;
    var Cnt: Codeunit "P6DEF Count"; VEnum: Enum "P6 Kind"; VTime: Time; VDT: DateTime; VGuid: Guid; VCode: Code[10]; Oth: Text[30];
}
page 77045 "P6DEF DOkKeep"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Typed";
    Caption = 'Cap DOkKeep';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(FCodeF; Rec.FCode) { ApplicationArea = All; } field(FIntF; Rec.FInt) { ApplicationArea = All; } field(FBigF; Rec.FBig) { ApplicationArea = All; } field(FDecF; Rec.FDec) { ApplicationArea = All; } field(FBoolF; Rec.FBool) { ApplicationArea = All; } field(FDateF; Rec.FDate) { ApplicationArea = All; } field(FTimeF; Rec.FTime) { ApplicationArea = All; } field(FDTF; Rec.FDT) { ApplicationArea = All; } field(FOptF; Rec.FOpt) { ApplicationArea = All; } field(FEnumF; Rec.FEnum) { ApplicationArea = All; } field(FGuidF; Rec.FGuid) { ApplicationArea = All; } field(VEnumF; VEnum) { ApplicationArea = All; } field(VTimeF; VTime) { ApplicationArea = All; } field(VDTF; VDT) { ApplicationArea = All; } field(VGuidF; VGuid) { ApplicationArea = All; } field(VCodeF; VCode) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin VEnum := Enum::"P6 Kind"::Two; VTime := 123000T; VDT := CreateDateTime(20260102D, 123000T); VGuid := '{11111111-2222-3333-4444-555555555555}'; VCode := 'ABC'; Oth := 'OPEN'; end; trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add(); Rec.FCode := 'ABC'; Rec.FInt := 7; Rec.FBig := 9; Rec.FDec := 2.5; Rec.FBool := true; Rec.FDate := 20260102D; Rec.FTime := 123000T; Rec.FDT := CreateDateTime(20260102D, 123000T); Rec.FOpt := Rec.FOpt::Beta; Rec.FEnum := Enum::"P6 Kind"::Two; Rec.FGuid := '{11111111-2222-3333-4444-555555555555}'; Rec.Name := 'WN';  end;
    var Cnt: Codeunit "P6DEF Count"; VEnum: Enum "P6 Kind"; VTime: Time; VDT: DateTime; VGuid: Guid; VCode: Code[10]; Oth: Text[30];
}
page 77046 "P6DEF FindDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap FindDlg';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnFindRecord(Which: Text): Boolean begin Cnt.AddFind(Which); exit(Rec.Find(Which)); end; trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add();  end;
    var Cnt: Codeunit "P6DEF Count"; 
}
page 77047 "P6DEF FindNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap FindNav';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnFindRecord(Which: Text): Boolean begin Cnt.AddFind(Which); exit(Rec.Find(Which)); end; trigger OnNewRecord(BelowxRec: Boolean)  begin Cnt.Add();  end;
    var Cnt: Codeunit "P6DEF Count"; 
}
page 77048 "P6DEF FDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap FDlg';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(VarF; V) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Oth := 'OPEN'; end;
    var Cnt: Codeunit "P6DEF Count"; V: Text[30]; Oth: Text[30];
}
page 77049 "P6DEF FNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap FNav';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(VarF; V) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Oth := 'OPEN'; end;
    var Cnt: Codeunit "P6DEF Count"; V: Text[30]; Oth: Text[30];
}
page 77050 "P6DEF FCard"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap FCard';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(VarF; V) { ApplicationArea = All; } field(OthF; Oth) { ApplicationArea = All; } } } }
    trigger OnOpenPage() begin Oth := 'OPEN'; end;
    var Cnt: Codeunit "P6DEF Count"; V: Text[30]; Oth: Text[30];
}
page 77051 "P6DEF LaunchDKeep" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoDKeep) { ApplicationArea = All; RunObject = page "P6DEF DKeep"; RunPageMode = Create; } } } var X: Integer; }
page 77052 "P6DEF LaunchDNew" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoDNew) { ApplicationArea = All; RunObject = page "P6DEF DNew"; RunPageMode = Create; } } } var X: Integer; }
page 77053 "P6DEF LaunchDOk" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoDOk) { ApplicationArea = All; RunObject = page "P6DEF DOk"; RunPageMode = Create; } } } var X: Integer; }
page 77054 "P6DEF LaunchDOkKeep" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoDOkKeep) { ApplicationArea = All; RunObject = page "P6DEF DOkKeep"; RunPageMode = Create; } } } var X: Integer; }
page 77055 "P6DEF LaunchE" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(ViewDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg"; RunPageMode = View;  } action(EditDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg"; RunPageMode = Edit;  } action(DefDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg";  } action(ViewNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav"; RunPageMode = View;  } action(EditNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav"; RunPageMode = Edit;  } action(DefNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav";  } } } var X: Integer; }
page 77056 "P6DEF HostE" { PageType = Card; ApplicationArea = All; SourceTable = "P6 Row"; layout { area(Content) { group(G) { field("No."; Rec."No.") { ApplicationArea = All; } } } } actions { area(Processing) { action(ViewRecDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg"; RunPageMode = View; RunPageOnRec = true; } action(EditRecDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg"; RunPageMode = Edit; RunPageOnRec = true; } action(DefRecDlg) { ApplicationArea = All; RunObject = page "P6DEF FindDlg"; RunPageOnRec = true; } action(ViewRecNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav"; RunPageMode = View; RunPageOnRec = true; } action(EditRecNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav"; RunPageMode = Edit; RunPageOnRec = true; } action(DefRecNav) { ApplicationArea = All; RunObject = page "P6DEF FindNav"; RunPageOnRec = true; } } }  }
page 77057 "P6DEF LaunchFDlg" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoFDlg) { ApplicationArea = All; RunObject = page "P6DEF FDlg"; RunPageMode = Create; } } } var X: Integer; }
page 77058 "P6DEF LaunchFNav" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoFNav) { ApplicationArea = All; RunObject = page "P6DEF FNav"; RunPageMode = Create; } } } var X: Integer; }
page 77059 "P6DEF LaunchFCard" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoFCard) { ApplicationArea = All; RunObject = page "P6DEF FCard"; RunPageMode = Create; } } } var X: Integer; }
codeunit 77144 "P6DEF Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P6DEF Log"; Cnt: Codeunit "P6DEF Count";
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
    procedure D_OE_Keep()
    var P: TestPage "P6DEF DKeep";
    begin
        Clean(); if TryCall_D_OE_Keep(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DKeep(P); W_DKeep(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_OE_Keep');
    end;
    [Test]
    [HandlerFunctions('H_DKeep')]
    procedure D_MH_Keep()
    var Pg: Page "P6DEF DKeep";
    begin
        Clean(); if TryCall_D_MH_Keep(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_MH_Keep');
    end;
    [Test]
    [HandlerFunctions('H_DKeep')]
    procedure D_AC_Keep()
    var L: TestPage "P6DEF LaunchDKeep";
    begin
        Clean(); if TryCall_D_AC_Keep(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=Yes;set=ok;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_AC_Keep');
    end;
    [Test]
    procedure D_ON_Keep()
    var P: TestPage "P6DEF DKeep";
    begin
        Clean(); if TryCall_D_ON_Keep(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DKeep(P); W_DKeep(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_ON_Keep');
    end;
    [Test]
    procedure D_OE_New()
    var P: TestPage "P6DEF DNew";
    begin
        Clean(); if TryCall_D_OE_New(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DNew(P); W_DNew(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DNew;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_OE_New');
    end;
    [Test]
    [HandlerFunctions('H_DNew')]
    procedure D_MH_New()
    var Pg: Page "P6DEF DNew";
    begin
        Clean(); if TryCall_D_MH_New(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DNew;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_MH_New');
    end;
    [Test]
    [HandlerFunctions('H_DNew')]
    procedure D_AC_New()
    var L: TestPage "P6DEF LaunchDNew";
    begin
        Clean(); if TryCall_D_AC_New(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DNew;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=Yes;set=ok;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_AC_New');
    end;
    [Test]
    procedure D_ON_New()
    var P: TestPage "P6DEF DNew";
    begin
        Clean(); if TryCall_D_ON_New(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DNew(P); W_DNew(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DNew;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=;vtime=;vdt=;vguid=;vcode=;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_ON_New');
    end;
    [Test]
    procedure D_OE_Ok()
    var P: TestPage "P6DEF DOk";
    begin
        Clean(); if TryCall_D_OE_Ok(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DOk(P); W_DOk(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DOk;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_OE_Ok');
    end;
    [Test]
    [HandlerFunctions('H_DOk')]
    procedure D_MH_Ok()
    var Pg: Page "P6DEF DOk";
    begin
        Clean(); if TryCall_D_MH_Ok(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DOk;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_MH_Ok');
    end;
    [Test]
    [HandlerFunctions('H_DOk')]
    procedure D_AC_Ok()
    var L: TestPage "P6DEF LaunchDOk";
    begin
        Clean(); if TryCall_D_AC_Ok(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DOk;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=;nameE=Yes;set=ok;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};venum=Two;v', CopyStr(Log.Get(), 1, 496), 'D_AC_Ok');
    end;
    [Test]
    procedure D_ON_Ok()
    var P: TestPage "P6DEF DOk";
    begin
        Clean(); if TryCall_D_ON_Ok(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DOk(P); W_DOk(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DOk;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_ON_Ok');
    end;
    [Test]
    procedure D_OE_OkKeep()
    var P: TestPage "P6DEF DOkKeep";
    begin
        Clean(); if TryCall_D_OE_OkKeep(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DOkKeep(P); W_DOkKeep(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DOkKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=OPEN;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_OE_OkKeep');
    end;
    [Test]
    [HandlerFunctions('H_DOkKeep')]
    procedure D_MH_OkKeep()
    var Pg: Page "P6DEF DOkKeep";
    begin
        Clean(); if TryCall_D_MH_OkKeep(Pg) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DOkKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=OPEN;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;ret=true;n=1;', Log.Get(), 'D_MH_OkKeep');
    end;
    [Test]
    [HandlerFunctions('H_DOkKeep')]
    procedure D_AC_OkKeep()
    var L: TestPage "P6DEF LaunchDOkKeep";
    begin
        Clean(); if TryCall_D_AC_OkKeep(L) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap DOkKeep;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=OPEN;nameE=Yes;set=ok;no=;name=WN;code=ABC;int=7;big=9;dec=2.50;bool=Yes;date=1/2/2026;time=12:30:00 PM;dt=1/2/2026 12:30 PM;opt=Beta;enum=Two;guid={11111111-2222-3333-4444-555555555555};ven', CopyStr(Log.Get(), 1, 496), 'D_AC_OkKeep');
    end;
    [Test]
    procedure D_ON_OkKeep()
    var P: TestPage "P6DEF DOkKeep";
    begin
        Clean(); if TryCall_D_ON_OkKeep(P) then S('ret', 'true') else begin S('ret', 'false'); Readers(); end; R_DOkKeep(P); W_DOkKeep(P);
        S('n', Cnt.Get());
        Assert.AreEqual('ret=true;n0=1;pe=Yes;cap=Cap DOkKeep;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=OPEN;nameE=No;set=ok;no=;name=;code=;int=;big=;dec=;bool=;date=;time=;dt=;opt=;enum=;guid=;venum=Two;vtime=12:30:00 PM;vdt=1/2/2026 12:30 PM;vguid={11111111-2222-3333-4444-555555555555};vcode=ABC;oth=x;n=1;', Log.Get(), 'D_ON_OkKeep');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_View_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.ViewDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_View_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_ViewRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.ViewRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_ViewRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_Edit_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.EditDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_Edit_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_EditRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.EditRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_EditRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_Def_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.DefDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_Def_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Empty_DefRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.DefRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindDlg;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_DefRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_View_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.ViewDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_View_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_ViewRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.ViewRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_ViewRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_Edit_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.EditDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_Edit_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_EditRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.EditRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_EditRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_Def_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.DefDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_Def_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Rows_DefRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.DefRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg - R1;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_DefRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_View_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.ViewDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_View_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_ViewRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.ViewRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_ViewRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_Edit_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.EditDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_Edit_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_EditRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.EditRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_EditRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_Def_Dlg()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.DefDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_Def_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindDlg')]
    procedure E_Blank_DefRec_Dlg()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.DefRecDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindDlg;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_DefRec_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_View_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.ViewNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_View_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_ViewRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.ViewRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_ViewRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_Edit_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.EditNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_Edit_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_EditRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.EditRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_EditRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_Def_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Clean(); L.OpenEdit(); L.DefNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_Def_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Empty_DefRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Clean(); L.OpenEdit(); L.DefRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=1;pe=Yes;cap=Cap FindNav;no=;name=;nameE=No;find=[=><];ret=ok;n=1;', Log.Get(), 'E_Empty_DefRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_View_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.ViewNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_View_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_ViewRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.ViewRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_ViewRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_Edit_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.EditNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_Edit_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_EditRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.EditRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_EditRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_Def_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        Init(); L.OpenEdit(); L.DefNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=><];ret=ok;n=0;', Log.Get(), 'E_Rows_Def_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Rows_DefRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        Init(); L.OpenEdit(); L.DefRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=R1;name=First;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Rows_DefRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_View_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.ViewNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_View_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_ViewRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.ViewRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_ViewRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_Edit_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.EditNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_Edit_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_EditRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.EditRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_EditRec_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_Def_Nav()
    var L: TestPage "P6DEF LaunchE";
    begin
        InitBlank(); L.OpenEdit(); L.DefNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_Def_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FindNav')]
    procedure E_Blank_DefRec_Nav()
    var L: TestPage "P6DEF HostE";
    begin
        InitBlank(); L.OpenEdit(); L.DefRecNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FindNav;no=;name=BlankKey;nameE=Yes;find=[=];ret=ok;n=0;', Log.Get(), 'E_Blank_DefRec_Nav');
    end;
    [Test]
    procedure F_ON_Dlg()
    var P: TestPage "P6DEF FDlg";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_FDlg(P); W_FDlg(P); if not Close_FDlg(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_ON_Dlg');
    end;
    [Test]
    procedure F_OE_Dlg()
    var P: TestPage "P6DEF FDlg";
    begin
        Clean(); P.OpenEdit(); S('ret', 'ok'); R_FDlg(P); W_FDlg(P); if not Close_FDlg(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OE_Dlg');
    end;
    [Test]
    procedure F_OV_Dlg()
    var P: TestPage "P6DEF FDlg";
    begin
        Clean(); P.OpenView(); S('ret', 'ok'); R_FDlg(P); W_FDlg(P); if not Close_FDlg(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OV_Dlg');
    end;
    [Test]
    procedure F_TR_Dlg()
    var Pg: Page "P6DEF FDlg"; P: TestPage "P6DEF FDlg";
    begin
        Clean(); P.Trap(); Pg.Run(); S('ret', 'ok'); R_FDlg(P); W_FDlg(P); if not Close_FDlg(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_TR_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FDlg')]
    procedure F_MH_Dlg()
    var Pg: Page "P6DEF FDlg";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;ret=ok;n=0;', Log.Get(), 'F_MH_Dlg');
    end;
    [Test]
    [HandlerFunctions('H_FDlg')]
    procedure F_AC_Dlg()
    var L: TestPage "P6DEF LaunchFDlg";
    begin
        Clean(); L.OpenEdit(); L.GoFDlg.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FDlg;no=;name=;var=;oth=OPEN;nameE=Yes;setname=ok;no=;name=Typed;var=;oth=OPEN;setvar=ok;no=;name=Typed;var=TypedV;oth=OPEN;setno=ok;no=;name=Typed;var=TypedV;oth=OPEN;ret=ok;n=0;', Log.Get(), 'F_AC_Dlg');
    end;
    [Test]
    procedure F_ON_Nav()
    var P: TestPage "P6DEF FNav";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_FNav(P); W_FNav(P); if not Close_FNav(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_ON_Nav');
    end;
    [Test]
    procedure F_OE_Nav()
    var P: TestPage "P6DEF FNav";
    begin
        Clean(); P.OpenEdit(); S('ret', 'ok'); R_FNav(P); W_FNav(P); if not Close_FNav(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OE_Nav');
    end;
    [Test]
    procedure F_OV_Nav()
    var P: TestPage "P6DEF FNav";
    begin
        Clean(); P.OpenView(); S('ret', 'ok'); R_FNav(P); W_FNav(P); if not Close_FNav(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OV_Nav');
    end;
    [Test]
    procedure F_TR_Nav()
    var Pg: Page "P6DEF FNav"; P: TestPage "P6DEF FNav";
    begin
        Clean(); P.Trap(); Pg.Run(); S('ret', 'ok'); R_FNav(P); W_FNav(P); if not Close_FNav(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_TR_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FNav')]
    procedure F_MH_Nav()
    var Pg: Page "P6DEF FNav";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;ret=ok;n=0;', Log.Get(), 'F_MH_Nav');
    end;
    [Test]
    [HandlerFunctions('H_FNav')]
    procedure F_AC_Nav()
    var L: TestPage "P6DEF LaunchFNav";
    begin
        Clean(); L.OpenEdit(); L.GoFNav.Invoke(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FNav;no=;name=;var=;oth=OPEN;nameE=Yes;setname=ok;no=;name=Typed;var=;oth=OPEN;setvar=ok;no=;name=Typed;var=TypedV;oth=OPEN;setno=ok;no=;name=Typed;var=TypedV;oth=OPEN;ret=ok;n=0;', Log.Get(), 'F_AC_Nav');
    end;
    [Test]
    procedure F_ON_Card()
    var P: TestPage "P6DEF FCard";
    begin
        Clean(); P.OpenNew(); S('ret', 'ok'); R_FCard(P); W_FCard(P); if not Close_FCard(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=New - Cap FCard;no=;name=;var=;oth=OPEN;nameE=Yes;setname=ok;no=;name=Typed;var=;oth=OPEN;setvar=ok;no=;name=Typed;var=TypedV;oth=OPEN;setno=ok;no=;name=Typed;var=TypedV;oth=OPEN;rows=1;blank=Typed;n=0;', Log.Get(), 'F_ON_Card');
    end;
    [Test]
    procedure F_OE_Card()
    var P: TestPage "P6DEF FCard";
    begin
        Clean(); P.OpenEdit(); S('ret', 'ok'); R_FCard(P); W_FCard(P); if not Close_FCard(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FCard;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OE_Card');
    end;
    [Test]
    procedure F_OV_Card()
    var P: TestPage "P6DEF FCard";
    begin
        Clean(); P.OpenView(); S('ret', 'ok'); R_FCard(P); W_FCard(P); if not Close_FCard(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=No;cap=Cap FCard;no=;name=;var=;oth=;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_OV_Card');
    end;
    [Test]
    procedure F_TR_Card()
    var Pg: Page "P6DEF FCard"; P: TestPage "P6DEF FCard";
    begin
        Clean(); P.Trap(); Pg.Run(); S('ret', 'ok'); R_FCard(P); W_FCard(P); if not Close_FCard(P) then E('close'); Stored();
        S('n', Cnt.Get());
        Assert.AreEqual('ret=ok;n0=0;pe=Yes;cap=Cap FCard;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;rows=0;n=0;', Log.Get(), 'F_TR_Card');
    end;
    [Test]
    [HandlerFunctions('H_FCard')]
    procedure F_MH_Card()
    var Pg: Page "P6DEF FCard";
    begin
        Clean(); Pg.RunModal(); S('ret', 'ok'); 
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;n0=0;pe=Yes;cap=Cap FCard;no=;name=;var=;oth=OPEN;nameE=No;setname=!The row does not exist on the TestPage.;no=;name=;var=;oth=OPEN;setvar=ok;no=;name=;var=TypedV;oth=OPEN;setno=!The row does not exist on the TestPage.;no=;name=;var=TypedV;oth=OPEN;ret=ok;n=0;', Log.Get(), 'F_MH_Card');
    end;

    local procedure P6Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    local procedure R_DKeep(var P: TestPage "P6DEF DKeep") begin S('n0', Cnt.Get()); if not Tpe_DKeep(P) then E('pe'); if not Tcap_DKeep(P) then E('cap'); if not Tno_DKeep(P) then E('no'); if not Tname_DKeep(P) then E('name'); if not Tcode_DKeep(P) then E('code'); if not Tint_DKeep(P) then E('int'); if not Tbig_DKeep(P) then E('big'); if not Tdec_DKeep(P) then E('dec'); if not Tbool_DKeep(P) then E('bool'); if not Tdate_DKeep(P) then E('date'); if not Ttime_DKeep(P) then E('time'); if not Tdt_DKeep(P) then E('dt'); if not Topt_DKeep(P) then E('opt'); if not Tenum_DKeep(P) then E('enum'); if not Tguid_DKeep(P) then E('guid'); if not Tvenum_DKeep(P) then E('venum'); if not Tvtime_DKeep(P) then E('vtime'); if not Tvdt_DKeep(P) then E('vdt'); if not Tvguid_DKeep(P) then E('vguid'); if not Tvcode_DKeep(P) then E('vcode'); if not Toth_DKeep(P) then E('oth'); if not TnameE_DKeep(P) then E('nameE'); end;
    local procedure W_DKeep(var P: TestPage "P6DEF DKeep") begin if S_DKeep(P) then S('set', 'ok') else E('set'); if not Tno_DKeep(P) then E('no'); if not Tname_DKeep(P) then E('name'); if not Tcode_DKeep(P) then E('code'); if not Tint_DKeep(P) then E('int'); if not Tbig_DKeep(P) then E('big'); if not Tdec_DKeep(P) then E('dec'); if not Tbool_DKeep(P) then E('bool'); if not Tdate_DKeep(P) then E('date'); if not Ttime_DKeep(P) then E('time'); if not Tdt_DKeep(P) then E('dt'); if not Topt_DKeep(P) then E('opt'); if not Tenum_DKeep(P) then E('enum'); if not Tguid_DKeep(P) then E('guid'); if not Tvenum_DKeep(P) then E('venum'); if not Tvtime_DKeep(P) then E('vtime'); if not Tvdt_DKeep(P) then E('vdt'); if not Tvguid_DKeep(P) then E('vguid'); if not Tvcode_DKeep(P) then E('vcode'); if not Toth_DKeep(P) then E('oth'); end;
    [TryFunction] local procedure TryCall_D_OE_Keep(var P: TestPage "P6DEF DKeep") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_DKeep(var P: TestPage "P6DEF DKeep") begin S('h', 'M'); R_DKeep(P); W_DKeep(P); end;
    [TryFunction] local procedure TryCall_D_MH_Keep(var Pg: Page "P6DEF DKeep") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_D_AC_Keep(var L: TestPage "P6DEF LaunchDKeep") begin L.OpenEdit(); L.GoDKeep.Invoke(); end;
    [TryFunction] local procedure TryCall_D_ON_Keep(var P: TestPage "P6DEF DKeep") begin P.OpenNew(); end;
    local procedure R_DNew(var P: TestPage "P6DEF DNew") begin S('n0', Cnt.Get()); if not Tpe_DNew(P) then E('pe'); if not Tcap_DNew(P) then E('cap'); if not Tno_DNew(P) then E('no'); if not Tname_DNew(P) then E('name'); if not Tcode_DNew(P) then E('code'); if not Tint_DNew(P) then E('int'); if not Tbig_DNew(P) then E('big'); if not Tdec_DNew(P) then E('dec'); if not Tbool_DNew(P) then E('bool'); if not Tdate_DNew(P) then E('date'); if not Ttime_DNew(P) then E('time'); if not Tdt_DNew(P) then E('dt'); if not Topt_DNew(P) then E('opt'); if not Tenum_DNew(P) then E('enum'); if not Tguid_DNew(P) then E('guid'); if not Tvenum_DNew(P) then E('venum'); if not Tvtime_DNew(P) then E('vtime'); if not Tvdt_DNew(P) then E('vdt'); if not Tvguid_DNew(P) then E('vguid'); if not Tvcode_DNew(P) then E('vcode'); if not Toth_DNew(P) then E('oth'); if not TnameE_DNew(P) then E('nameE'); end;
    local procedure W_DNew(var P: TestPage "P6DEF DNew") begin if S_DNew(P) then S('set', 'ok') else E('set'); if not Tno_DNew(P) then E('no'); if not Tname_DNew(P) then E('name'); if not Tcode_DNew(P) then E('code'); if not Tint_DNew(P) then E('int'); if not Tbig_DNew(P) then E('big'); if not Tdec_DNew(P) then E('dec'); if not Tbool_DNew(P) then E('bool'); if not Tdate_DNew(P) then E('date'); if not Ttime_DNew(P) then E('time'); if not Tdt_DNew(P) then E('dt'); if not Topt_DNew(P) then E('opt'); if not Tenum_DNew(P) then E('enum'); if not Tguid_DNew(P) then E('guid'); if not Tvenum_DNew(P) then E('venum'); if not Tvtime_DNew(P) then E('vtime'); if not Tvdt_DNew(P) then E('vdt'); if not Tvguid_DNew(P) then E('vguid'); if not Tvcode_DNew(P) then E('vcode'); if not Toth_DNew(P) then E('oth'); end;
    [TryFunction] local procedure TryCall_D_OE_New(var P: TestPage "P6DEF DNew") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_DNew(var P: TestPage "P6DEF DNew") begin S('h', 'M'); R_DNew(P); W_DNew(P); end;
    [TryFunction] local procedure TryCall_D_MH_New(var Pg: Page "P6DEF DNew") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_D_AC_New(var L: TestPage "P6DEF LaunchDNew") begin L.OpenEdit(); L.GoDNew.Invoke(); end;
    [TryFunction] local procedure TryCall_D_ON_New(var P: TestPage "P6DEF DNew") begin P.OpenNew(); end;
    local procedure R_DOk(var P: TestPage "P6DEF DOk") begin S('n0', Cnt.Get()); if not Tpe_DOk(P) then E('pe'); if not Tcap_DOk(P) then E('cap'); if not Tno_DOk(P) then E('no'); if not Tname_DOk(P) then E('name'); if not Tcode_DOk(P) then E('code'); if not Tint_DOk(P) then E('int'); if not Tbig_DOk(P) then E('big'); if not Tdec_DOk(P) then E('dec'); if not Tbool_DOk(P) then E('bool'); if not Tdate_DOk(P) then E('date'); if not Ttime_DOk(P) then E('time'); if not Tdt_DOk(P) then E('dt'); if not Topt_DOk(P) then E('opt'); if not Tenum_DOk(P) then E('enum'); if not Tguid_DOk(P) then E('guid'); if not Tvenum_DOk(P) then E('venum'); if not Tvtime_DOk(P) then E('vtime'); if not Tvdt_DOk(P) then E('vdt'); if not Tvguid_DOk(P) then E('vguid'); if not Tvcode_DOk(P) then E('vcode'); if not Toth_DOk(P) then E('oth'); if not TnameE_DOk(P) then E('nameE'); end;
    local procedure W_DOk(var P: TestPage "P6DEF DOk") begin if S_DOk(P) then S('set', 'ok') else E('set'); if not Tno_DOk(P) then E('no'); if not Tname_DOk(P) then E('name'); if not Tcode_DOk(P) then E('code'); if not Tint_DOk(P) then E('int'); if not Tbig_DOk(P) then E('big'); if not Tdec_DOk(P) then E('dec'); if not Tbool_DOk(P) then E('bool'); if not Tdate_DOk(P) then E('date'); if not Ttime_DOk(P) then E('time'); if not Tdt_DOk(P) then E('dt'); if not Topt_DOk(P) then E('opt'); if not Tenum_DOk(P) then E('enum'); if not Tguid_DOk(P) then E('guid'); if not Tvenum_DOk(P) then E('venum'); if not Tvtime_DOk(P) then E('vtime'); if not Tvdt_DOk(P) then E('vdt'); if not Tvguid_DOk(P) then E('vguid'); if not Tvcode_DOk(P) then E('vcode'); if not Toth_DOk(P) then E('oth'); end;
    [TryFunction] local procedure TryCall_D_OE_Ok(var P: TestPage "P6DEF DOk") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_DOk(var P: TestPage "P6DEF DOk") begin S('h', 'M'); R_DOk(P); W_DOk(P); end;
    [TryFunction] local procedure TryCall_D_MH_Ok(var Pg: Page "P6DEF DOk") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_D_AC_Ok(var L: TestPage "P6DEF LaunchDOk") begin L.OpenEdit(); L.GoDOk.Invoke(); end;
    [TryFunction] local procedure TryCall_D_ON_Ok(var P: TestPage "P6DEF DOk") begin P.OpenNew(); end;
    local procedure R_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('n0', Cnt.Get()); if not Tpe_DOkKeep(P) then E('pe'); if not Tcap_DOkKeep(P) then E('cap'); if not Tno_DOkKeep(P) then E('no'); if not Tname_DOkKeep(P) then E('name'); if not Tcode_DOkKeep(P) then E('code'); if not Tint_DOkKeep(P) then E('int'); if not Tbig_DOkKeep(P) then E('big'); if not Tdec_DOkKeep(P) then E('dec'); if not Tbool_DOkKeep(P) then E('bool'); if not Tdate_DOkKeep(P) then E('date'); if not Ttime_DOkKeep(P) then E('time'); if not Tdt_DOkKeep(P) then E('dt'); if not Topt_DOkKeep(P) then E('opt'); if not Tenum_DOkKeep(P) then E('enum'); if not Tguid_DOkKeep(P) then E('guid'); if not Tvenum_DOkKeep(P) then E('venum'); if not Tvtime_DOkKeep(P) then E('vtime'); if not Tvdt_DOkKeep(P) then E('vdt'); if not Tvguid_DOkKeep(P) then E('vguid'); if not Tvcode_DOkKeep(P) then E('vcode'); if not Toth_DOkKeep(P) then E('oth'); if not TnameE_DOkKeep(P) then E('nameE'); end;
    local procedure W_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin if S_DOkKeep(P) then S('set', 'ok') else E('set'); if not Tno_DOkKeep(P) then E('no'); if not Tname_DOkKeep(P) then E('name'); if not Tcode_DOkKeep(P) then E('code'); if not Tint_DOkKeep(P) then E('int'); if not Tbig_DOkKeep(P) then E('big'); if not Tdec_DOkKeep(P) then E('dec'); if not Tbool_DOkKeep(P) then E('bool'); if not Tdate_DOkKeep(P) then E('date'); if not Ttime_DOkKeep(P) then E('time'); if not Tdt_DOkKeep(P) then E('dt'); if not Topt_DOkKeep(P) then E('opt'); if not Tenum_DOkKeep(P) then E('enum'); if not Tguid_DOkKeep(P) then E('guid'); if not Tvenum_DOkKeep(P) then E('venum'); if not Tvtime_DOkKeep(P) then E('vtime'); if not Tvdt_DOkKeep(P) then E('vdt'); if not Tvguid_DOkKeep(P) then E('vguid'); if not Tvcode_DOkKeep(P) then E('vcode'); if not Toth_DOkKeep(P) then E('oth'); end;
    [TryFunction] local procedure TryCall_D_OE_OkKeep(var P: TestPage "P6DEF DOkKeep") begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('h', 'M'); R_DOkKeep(P); W_DOkKeep(P); end;
    [TryFunction] local procedure TryCall_D_MH_OkKeep(var Pg: Page "P6DEF DOkKeep") begin Pg.RunModal(); end;
    [TryFunction] local procedure TryCall_D_AC_OkKeep(var L: TestPage "P6DEF LaunchDOkKeep") begin L.OpenEdit(); L.GoDOkKeep.Invoke(); end;
    [TryFunction] local procedure TryCall_D_ON_OkKeep(var P: TestPage "P6DEF DOkKeep") begin P.OpenNew(); end;
    [ModalPageHandler] procedure H_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('h', 'M'); R_FindDlg(P); S('find', Cnt.Finds()); end;
    [ModalPageHandler] procedure H_FindNav(var P: TestPage "P6DEF FindNav") begin S('h', 'M'); R_FindNav(P); S('find', Cnt.Finds()); end;
    local procedure R_FDlg(var P: TestPage "P6DEF FDlg") begin S('n0', Cnt.Get()); if not Tpe_FDlg(P) then E('pe'); if not Tcap_FDlg(P) then E('cap'); if not Tno_FDlg(P) then E('no'); if not Tname_FDlg(P) then E('name'); if not Tvar_FDlg(P) then E('var'); if not Toth_FDlg(P) then E('oth'); if not TnameE_FDlg(P) then E('nameE'); end;
    [TryFunction] local procedure Close_FDlg(var P: TestPage "P6DEF FDlg") begin P.Close(); end;
    local procedure W_FDlg(var P: TestPage "P6DEF FDlg") begin if Setname_FDlg(P) then S('setname', 'ok') else E('setname'); if not Tno_FDlg(P) then E('no'); if not Tname_FDlg(P) then E('name'); if not Tvar_FDlg(P) then E('var'); if not Toth_FDlg(P) then E('oth'); if Setvar_FDlg(P) then S('setvar', 'ok') else E('setvar'); if not Tno_FDlg(P) then E('no'); if not Tname_FDlg(P) then E('name'); if not Tvar_FDlg(P) then E('var'); if not Toth_FDlg(P) then E('oth'); if Setno_FDlg(P) then S('setno', 'ok') else E('setno'); if not Tno_FDlg(P) then E('no'); if not Tname_FDlg(P) then E('name'); if not Tvar_FDlg(P) then E('var'); if not Toth_FDlg(P) then E('oth');  end;
    local procedure Stored() var Row: Record "P6 Row"; begin S('rows', Row.Count()); if Row.Get('') then S('blank', Row.Name); if Row.Get('N1') then S('n1', Row.Name); end;
    [ModalPageHandler] procedure H_FDlg(var P: TestPage "P6DEF FDlg") begin S('h', 'M'); R_FDlg(P); W_FDlg(P); end;
    local procedure R_FNav(var P: TestPage "P6DEF FNav") begin S('n0', Cnt.Get()); if not Tpe_FNav(P) then E('pe'); if not Tcap_FNav(P) then E('cap'); if not Tno_FNav(P) then E('no'); if not Tname_FNav(P) then E('name'); if not Tvar_FNav(P) then E('var'); if not Toth_FNav(P) then E('oth'); if not TnameE_FNav(P) then E('nameE'); end;
    [TryFunction] local procedure Close_FNav(var P: TestPage "P6DEF FNav") begin P.Close(); end;
    local procedure W_FNav(var P: TestPage "P6DEF FNav") begin if Setname_FNav(P) then S('setname', 'ok') else E('setname'); if not Tno_FNav(P) then E('no'); if not Tname_FNav(P) then E('name'); if not Tvar_FNav(P) then E('var'); if not Toth_FNav(P) then E('oth'); if Setvar_FNav(P) then S('setvar', 'ok') else E('setvar'); if not Tno_FNav(P) then E('no'); if not Tname_FNav(P) then E('name'); if not Tvar_FNav(P) then E('var'); if not Toth_FNav(P) then E('oth'); if Setno_FNav(P) then S('setno', 'ok') else E('setno'); if not Tno_FNav(P) then E('no'); if not Tname_FNav(P) then E('name'); if not Tvar_FNav(P) then E('var'); if not Toth_FNav(P) then E('oth');  end;
    [ModalPageHandler] procedure H_FNav(var P: TestPage "P6DEF FNav") begin S('h', 'M'); R_FNav(P); W_FNav(P); end;
    local procedure R_FCard(var P: TestPage "P6DEF FCard") begin S('n0', Cnt.Get()); if not Tpe_FCard(P) then E('pe'); if not Tcap_FCard(P) then E('cap'); if not Tno_FCard(P) then E('no'); if not Tname_FCard(P) then E('name'); if not Tvar_FCard(P) then E('var'); if not Toth_FCard(P) then E('oth'); if not TnameE_FCard(P) then E('nameE'); end;
    [TryFunction] local procedure Close_FCard(var P: TestPage "P6DEF FCard") begin P.Close(); end;
    local procedure W_FCard(var P: TestPage "P6DEF FCard") begin if Setname_FCard(P) then S('setname', 'ok') else E('setname'); if not Tno_FCard(P) then E('no'); if not Tname_FCard(P) then E('name'); if not Tvar_FCard(P) then E('var'); if not Toth_FCard(P) then E('oth'); if Setvar_FCard(P) then S('setvar', 'ok') else E('setvar'); if not Tno_FCard(P) then E('no'); if not Tname_FCard(P) then E('name'); if not Tvar_FCard(P) then E('var'); if not Toth_FCard(P) then E('oth'); if Setno_FCard(P) then S('setno', 'ok') else E('setno'); if not Tno_FCard(P) then E('no'); if not Tname_FCard(P) then E('name'); if not Tvar_FCard(P) then E('var'); if not Toth_FCard(P) then E('oth');  end;
    [ModalPageHandler] procedure H_FCard(var P: TestPage "P6DEF FCard") begin S('h', 'M'); R_FCard(P); W_FCard(P); end;

    [TryFunction] local procedure Tpe_DKeep(var P: TestPage "P6DEF DKeep") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DKeep(var P: TestPage "P6DEF DKeep") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DKeep(var P: TestPage "P6DEF DKeep") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DKeep(var P: TestPage "P6DEF DKeep") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tcode_DKeep(var P: TestPage "P6DEF DKeep") begin S('code', P.FCodeF.Value()); end;
    [TryFunction] local procedure Tint_DKeep(var P: TestPage "P6DEF DKeep") begin S('int', P.FIntF.Value()); end;
    [TryFunction] local procedure Tbig_DKeep(var P: TestPage "P6DEF DKeep") begin S('big', P.FBigF.Value()); end;
    [TryFunction] local procedure Tdec_DKeep(var P: TestPage "P6DEF DKeep") begin S('dec', P.FDecF.Value()); end;
    [TryFunction] local procedure Tbool_DKeep(var P: TestPage "P6DEF DKeep") begin S('bool', P.FBoolF.Value()); end;
    [TryFunction] local procedure Tdate_DKeep(var P: TestPage "P6DEF DKeep") begin S('date', P.FDateF.Value()); end;
    [TryFunction] local procedure Ttime_DKeep(var P: TestPage "P6DEF DKeep") begin S('time', P.FTimeF.Value()); end;
    [TryFunction] local procedure Tdt_DKeep(var P: TestPage "P6DEF DKeep") begin S('dt', P.FDTF.Value()); end;
    [TryFunction] local procedure Topt_DKeep(var P: TestPage "P6DEF DKeep") begin S('opt', P.FOptF.Value()); end;
    [TryFunction] local procedure Tenum_DKeep(var P: TestPage "P6DEF DKeep") begin S('enum', P.FEnumF.Value()); end;
    [TryFunction] local procedure Tguid_DKeep(var P: TestPage "P6DEF DKeep") begin S('guid', P.FGuidF.Value()); end;
    [TryFunction] local procedure Tvenum_DKeep(var P: TestPage "P6DEF DKeep") begin S('venum', P.VEnumF.Value()); end;
    [TryFunction] local procedure Tvtime_DKeep(var P: TestPage "P6DEF DKeep") begin S('vtime', P.VTimeF.Value()); end;
    [TryFunction] local procedure Tvdt_DKeep(var P: TestPage "P6DEF DKeep") begin S('vdt', P.VDTF.Value()); end;
    [TryFunction] local procedure Tvguid_DKeep(var P: TestPage "P6DEF DKeep") begin S('vguid', P.VGuidF.Value()); end;
    [TryFunction] local procedure Tvcode_DKeep(var P: TestPage "P6DEF DKeep") begin S('vcode', P.VCodeF.Value()); end;
    [TryFunction] local procedure Toth_DKeep(var P: TestPage "P6DEF DKeep") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_DKeep(var P: TestPage "P6DEF DKeep") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure S_DKeep(var P: TestPage "P6DEF DKeep") begin P.OthF.SetValue('x'); end;
    [TryFunction] local procedure Tpe_DNew(var P: TestPage "P6DEF DNew") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DNew(var P: TestPage "P6DEF DNew") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DNew(var P: TestPage "P6DEF DNew") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DNew(var P: TestPage "P6DEF DNew") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tcode_DNew(var P: TestPage "P6DEF DNew") begin S('code', P.FCodeF.Value()); end;
    [TryFunction] local procedure Tint_DNew(var P: TestPage "P6DEF DNew") begin S('int', P.FIntF.Value()); end;
    [TryFunction] local procedure Tbig_DNew(var P: TestPage "P6DEF DNew") begin S('big', P.FBigF.Value()); end;
    [TryFunction] local procedure Tdec_DNew(var P: TestPage "P6DEF DNew") begin S('dec', P.FDecF.Value()); end;
    [TryFunction] local procedure Tbool_DNew(var P: TestPage "P6DEF DNew") begin S('bool', P.FBoolF.Value()); end;
    [TryFunction] local procedure Tdate_DNew(var P: TestPage "P6DEF DNew") begin S('date', P.FDateF.Value()); end;
    [TryFunction] local procedure Ttime_DNew(var P: TestPage "P6DEF DNew") begin S('time', P.FTimeF.Value()); end;
    [TryFunction] local procedure Tdt_DNew(var P: TestPage "P6DEF DNew") begin S('dt', P.FDTF.Value()); end;
    [TryFunction] local procedure Topt_DNew(var P: TestPage "P6DEF DNew") begin S('opt', P.FOptF.Value()); end;
    [TryFunction] local procedure Tenum_DNew(var P: TestPage "P6DEF DNew") begin S('enum', P.FEnumF.Value()); end;
    [TryFunction] local procedure Tguid_DNew(var P: TestPage "P6DEF DNew") begin S('guid', P.FGuidF.Value()); end;
    [TryFunction] local procedure Tvenum_DNew(var P: TestPage "P6DEF DNew") begin S('venum', P.VEnumF.Value()); end;
    [TryFunction] local procedure Tvtime_DNew(var P: TestPage "P6DEF DNew") begin S('vtime', P.VTimeF.Value()); end;
    [TryFunction] local procedure Tvdt_DNew(var P: TestPage "P6DEF DNew") begin S('vdt', P.VDTF.Value()); end;
    [TryFunction] local procedure Tvguid_DNew(var P: TestPage "P6DEF DNew") begin S('vguid', P.VGuidF.Value()); end;
    [TryFunction] local procedure Tvcode_DNew(var P: TestPage "P6DEF DNew") begin S('vcode', P.VCodeF.Value()); end;
    [TryFunction] local procedure Toth_DNew(var P: TestPage "P6DEF DNew") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_DNew(var P: TestPage "P6DEF DNew") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure S_DNew(var P: TestPage "P6DEF DNew") begin P.OthF.SetValue('x'); end;
    [TryFunction] local procedure Tpe_DOk(var P: TestPage "P6DEF DOk") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DOk(var P: TestPage "P6DEF DOk") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DOk(var P: TestPage "P6DEF DOk") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DOk(var P: TestPage "P6DEF DOk") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tcode_DOk(var P: TestPage "P6DEF DOk") begin S('code', P.FCodeF.Value()); end;
    [TryFunction] local procedure Tint_DOk(var P: TestPage "P6DEF DOk") begin S('int', P.FIntF.Value()); end;
    [TryFunction] local procedure Tbig_DOk(var P: TestPage "P6DEF DOk") begin S('big', P.FBigF.Value()); end;
    [TryFunction] local procedure Tdec_DOk(var P: TestPage "P6DEF DOk") begin S('dec', P.FDecF.Value()); end;
    [TryFunction] local procedure Tbool_DOk(var P: TestPage "P6DEF DOk") begin S('bool', P.FBoolF.Value()); end;
    [TryFunction] local procedure Tdate_DOk(var P: TestPage "P6DEF DOk") begin S('date', P.FDateF.Value()); end;
    [TryFunction] local procedure Ttime_DOk(var P: TestPage "P6DEF DOk") begin S('time', P.FTimeF.Value()); end;
    [TryFunction] local procedure Tdt_DOk(var P: TestPage "P6DEF DOk") begin S('dt', P.FDTF.Value()); end;
    [TryFunction] local procedure Topt_DOk(var P: TestPage "P6DEF DOk") begin S('opt', P.FOptF.Value()); end;
    [TryFunction] local procedure Tenum_DOk(var P: TestPage "P6DEF DOk") begin S('enum', P.FEnumF.Value()); end;
    [TryFunction] local procedure Tguid_DOk(var P: TestPage "P6DEF DOk") begin S('guid', P.FGuidF.Value()); end;
    [TryFunction] local procedure Tvenum_DOk(var P: TestPage "P6DEF DOk") begin S('venum', P.VEnumF.Value()); end;
    [TryFunction] local procedure Tvtime_DOk(var P: TestPage "P6DEF DOk") begin S('vtime', P.VTimeF.Value()); end;
    [TryFunction] local procedure Tvdt_DOk(var P: TestPage "P6DEF DOk") begin S('vdt', P.VDTF.Value()); end;
    [TryFunction] local procedure Tvguid_DOk(var P: TestPage "P6DEF DOk") begin S('vguid', P.VGuidF.Value()); end;
    [TryFunction] local procedure Tvcode_DOk(var P: TestPage "P6DEF DOk") begin S('vcode', P.VCodeF.Value()); end;
    [TryFunction] local procedure Toth_DOk(var P: TestPage "P6DEF DOk") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_DOk(var P: TestPage "P6DEF DOk") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure S_DOk(var P: TestPage "P6DEF DOk") begin P.OthF.SetValue('x'); end;
    [TryFunction] local procedure Tpe_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tcode_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('code', P.FCodeF.Value()); end;
    [TryFunction] local procedure Tint_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('int', P.FIntF.Value()); end;
    [TryFunction] local procedure Tbig_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('big', P.FBigF.Value()); end;
    [TryFunction] local procedure Tdec_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('dec', P.FDecF.Value()); end;
    [TryFunction] local procedure Tbool_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('bool', P.FBoolF.Value()); end;
    [TryFunction] local procedure Tdate_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('date', P.FDateF.Value()); end;
    [TryFunction] local procedure Ttime_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('time', P.FTimeF.Value()); end;
    [TryFunction] local procedure Tdt_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('dt', P.FDTF.Value()); end;
    [TryFunction] local procedure Topt_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('opt', P.FOptF.Value()); end;
    [TryFunction] local procedure Tenum_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('enum', P.FEnumF.Value()); end;
    [TryFunction] local procedure Tguid_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('guid', P.FGuidF.Value()); end;
    [TryFunction] local procedure Tvenum_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('venum', P.VEnumF.Value()); end;
    [TryFunction] local procedure Tvtime_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('vtime', P.VTimeF.Value()); end;
    [TryFunction] local procedure Tvdt_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('vdt', P.VDTF.Value()); end;
    [TryFunction] local procedure Tvguid_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('vguid', P.VGuidF.Value()); end;
    [TryFunction] local procedure Tvcode_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('vcode', P.VCodeF.Value()); end;
    [TryFunction] local procedure Toth_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure S_DOkKeep(var P: TestPage "P6DEF DOkKeep") begin P.OthF.SetValue('x'); end;
    local procedure R_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('n0', Cnt.Get()); if not Tpe_FindDlg(P) then E('pe'); if not Tcap_FindDlg(P) then E('cap'); if not Tno_FindDlg(P) then E('no'); if not Tname_FindDlg(P) then E('name'); if not TnameE_FindDlg(P) then E('nameE'); end;
    local procedure R_FindNav(var P: TestPage "P6DEF FindNav") begin S('n0', Cnt.Get()); if not Tpe_FindNav(P) then E('pe'); if not Tcap_FindNav(P) then E('cap'); if not Tno_FindNav(P) then E('no'); if not Tname_FindNav(P) then E('name'); if not TnameE_FindNav(P) then E('nameE'); end;
    [TryFunction] local procedure Tpe_FDlg(var P: TestPage "P6DEF FDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FDlg(var P: TestPage "P6DEF FDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FDlg(var P: TestPage "P6DEF FDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FDlg(var P: TestPage "P6DEF FDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tvar_FDlg(var P: TestPage "P6DEF FDlg") begin S('var', P.VarF.Value()); end;
    [TryFunction] local procedure Toth_FDlg(var P: TestPage "P6DEF FDlg") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_FDlg(var P: TestPage "P6DEF FDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Setname_FDlg(var P: TestPage "P6DEF FDlg") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure Setvar_FDlg(var P: TestPage "P6DEF FDlg") begin P.VarF.SetValue('TypedV'); end;
    [TryFunction] local procedure Setno_FDlg(var P: TestPage "P6DEF FDlg") begin P."No.".SetValue('N1'); end;
    [TryFunction] local procedure Tpe_FNav(var P: TestPage "P6DEF FNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FNav(var P: TestPage "P6DEF FNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FNav(var P: TestPage "P6DEF FNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FNav(var P: TestPage "P6DEF FNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tvar_FNav(var P: TestPage "P6DEF FNav") begin S('var', P.VarF.Value()); end;
    [TryFunction] local procedure Toth_FNav(var P: TestPage "P6DEF FNav") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_FNav(var P: TestPage "P6DEF FNav") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Setname_FNav(var P: TestPage "P6DEF FNav") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure Setvar_FNav(var P: TestPage "P6DEF FNav") begin P.VarF.SetValue('TypedV'); end;
    [TryFunction] local procedure Setno_FNav(var P: TestPage "P6DEF FNav") begin P."No.".SetValue('N1'); end;
    [TryFunction] local procedure Tpe_FCard(var P: TestPage "P6DEF FCard") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FCard(var P: TestPage "P6DEF FCard") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FCard(var P: TestPage "P6DEF FCard") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FCard(var P: TestPage "P6DEF FCard") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure Tvar_FCard(var P: TestPage "P6DEF FCard") begin S('var', P.VarF.Value()); end;
    [TryFunction] local procedure Toth_FCard(var P: TestPage "P6DEF FCard") begin S('oth', P.OthF.Value()); end;
    [TryFunction] local procedure TnameE_FCard(var P: TestPage "P6DEF FCard") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Setname_FCard(var P: TestPage "P6DEF FCard") begin P.NameF.SetValue('Typed'); end;
    [TryFunction] local procedure Setvar_FCard(var P: TestPage "P6DEF FCard") begin P.VarF.SetValue('TypedV'); end;
    [TryFunction] local procedure Setno_FCard(var P: TestPage "P6DEF FCard") begin P."No.".SetValue('N1'); end;
    [TryFunction] local procedure Tpe_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_FindDlg(var P: TestPage "P6DEF FindDlg") begin S('nameE', P.NameF.Editable()); end;
    [TryFunction] local procedure Tpe_FindNav(var P: TestPage "P6DEF FindNav") begin S('pe', P.Editable()); end;
    [TryFunction] local procedure Tcap_FindNav(var P: TestPage "P6DEF FindNav") begin S('cap', P.Caption()); end;
    [TryFunction] local procedure Tno_FindNav(var P: TestPage "P6DEF FindNav") begin S('no', P."No.".Value()); end;
    [TryFunction] local procedure Tname_FindNav(var P: TestPage "P6DEF FindNav") begin S('name', P.NameF.Value()); end;
    [TryFunction] local procedure TnameE_FindNav(var P: TestPage "P6DEF FindNav") begin S('nameE', P.NameF.Editable()); end;
    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
