// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): the error readers after a dialog open aborted and while a dialog holds an error. Measured on BC 28.5.
// Each test collects what it sees into one text and asserts it once. A shape that ends the test (a page abort,
// a client exception) is not asserted.

codeunit 77107 "P6H Count"
{
    SingleInstance = true;
    var N: Integer; F: Text;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure AddFind(Which: Text) begin F += '[' + Which + ']'; end;
    procedure Finds(): Text begin exit(F); end;
    procedure Reset() begin N := 0; F := ''; end;
}
codeunit 77108 "P6H Log"
{
    SingleInstance = true;
    var Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}
page 77023 "P6H ATf"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ATf';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Rec.TestField(Name); end;
    var Cnt: Codeunit "P6H Count"; 
}
page 77061 "P6H ADiv"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap ADiv';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); I := 0; I := 1 div I; end;
    var Cnt: Codeunit "P6H Count"; 
}
page 77026 "P6H AErr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AErr';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Error('boom'); end;
    var Cnt: Codeunit "P6H Count"; 
}
page 77027 "P6H AGet"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap AGet';
    
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }
    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; Rel: Record "P6 Rel"; I: Integer; Arr: array[3] of Integer; begin Cnt.Add(); Other.Get('NOPE'); end;
    var Cnt: Codeunit "P6H Count"; 
}
page 77028 "P6H Launch" { PageType = Card; ApplicationArea = All;  layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } } actions { area(Processing) { action(GoATf) { ApplicationArea = All; RunObject = page "P6H ATf"; RunPageMode = Create; } action(GoADiv) { ApplicationArea = All; RunObject = page "P6H ADiv"; RunPageMode = Create; } action(GoAErr) { ApplicationArea = All; RunObject = page "P6H AErr"; RunPageMode = Create; } action(GoAGet) { ApplicationArea = All; RunObject = page "P6H AGet"; RunPageMode = Create; } } } var X: Integer; }
codeunit 77109 "P6H Tests"
{
    Subtype = Test;
    var Assert: Codeunit Assert; Log: Codeunit "P6H Log"; Cnt: Codeunit "P6H Count";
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
    [HandlerFunctions('PH_ATf')]
    procedure Ae_PH_Tf()
    var Pg: Page "P6H ATf"; P6Used: Page "P6H ATf";
    begin
        Clean(); asserterror Pg.Run(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_Tf');
        P6Stored(); P6Used.Run();
    end;
    [Test]
    procedure Ae_OE_Tf()
    var P: TestPage "P6H ATf";
    begin
        Clean(); asserterror P.OpenEdit(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Name must have a value in P6 Row: No.=. It cannot be zero or empty.;textx=Name must have a value in P6 Row: <redacted>. It cannot be zero or empty.;code=TestField:TargetInvocation;n=1;', Log.Get(), 'Ae_OE_Tf');
    end;
    [Test]
    procedure T_OE_Tf()
    begin
        Clean(); asserterror if Try_ATf() then; Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Page Cap ATf has to close.;textx=;code=FormAbort:TestField;n=1;', Log.Get(), 'T_OE_Tf');
    end;
    [Test]
    procedure O_OE_Tf()
    var P: TestPage "P6H ATf"; Row: Record "P6 Row";
    begin
        Clean(); asserterror P.OpenEdit(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert(); Commit(); P.OpenEdit(); S('name', P.NameF.Value());
        S('n', Cnt.Get());
        Assert.AreEqual('name=First;n=1;', Log.Get(), 'O_OE_Tf');
    end;
    [Test]
    [HandlerFunctions('PH_ADiv')]
    procedure Ae_PH_Div()
    var Pg: Page "P6H ADiv"; P6Used: Page "P6H ADiv";
    begin
        Clean(); asserterror Pg.Run(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Attempted to divide by zero.;textx=Attempted to divide by zero.;code=AL:TargetInvocation;n=1;', Log.Get(), 'Ae_PH_Div');
        P6Stored(); P6Used.Run();
    end;
    [Test]
    procedure Ae_OE_Div()
    var P: TestPage "P6H ADiv";
    begin
        Clean(); asserterror P.OpenEdit(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Attempted to divide by zero.;textx=Attempted to divide by zero.;code=AL:TargetInvocation;n=1;', Log.Get(), 'Ae_OE_Div');
    end;
    [Test]
    procedure T_OE_Div()
    begin
        Clean(); asserterror if Try_ADiv() then; Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=Page Cap ADiv has to close.;textx=;code=FormAbort:AL;n=1;', Log.Get(), 'T_OE_Div');
    end;
    [Test]
    procedure O_OE_Div()
    var P: TestPage "P6H ADiv"; Row: Record "P6 Row";
    begin
        Clean(); asserterror P.OpenEdit(); Row."No." := 'R1'; Row.Name := 'First'; Row.Insert(); Commit(); P.OpenEdit(); S('name', P.NameF.Value());
        S('n', Cnt.Get());
        Assert.AreEqual('name=First;n=1;', Log.Get(), 'O_OE_Div');
    end;
    [Test]
    procedure H_OE_Err()
    var P: TestPage "P6H AErr";
    begin
        Clean(); P.OpenEdit(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=boom;textx=Use ERROR with a text constant to improve telemetry details;code=Dialog:TargetInvocation;n=1;', Log.Get(), 'H_OE_Err');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure H_MH_Err()
    var Pg: Page "P6H AErr";
    begin
        Clean(); Pg.RunModal();
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;text=boom;textx=Use ERROR with a text constant to improve telemetry details;code=Dialog:TargetInvocation;n=1;', Log.Get(), 'H_MH_Err');
    end;
    [Test]
    [HandlerFunctions('H_AErr')]
    procedure H_AC_Err()
    var L: TestPage "P6H Launch";
    begin
        Clean(); L.OpenEdit(); L.GoAErr.Invoke();
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;text=boom;textx=Use ERROR with a text constant to improve telemetry details;code=Dialog:TargetInvocation;n=1;', Log.Get(), 'H_AC_Err');
    end;
    [Test]
    procedure H_OE_Get()
    var P: TestPage "P6H AGet";
    begin
        Clean(); P.OpenEdit(); Readers();
        S('n', Cnt.Get());
        Assert.AreEqual('text=The P6 Aux does not exist. Identification fields and values: No.=''NOPE'';textx=The P6 Aux does not exist. Identification fields and values: <redacted>;code=DB:RecordNotFound;n=1;', Log.Get(), 'H_OE_Get');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure H_MH_Get()
    var Pg: Page "P6H AGet";
    begin
        Clean(); Pg.RunModal();
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;text=The P6 Aux does not exist. Identification fields and values: No.=''NOPE'';textx=The P6 Aux does not exist. Identification fields and values: <redacted>;code=DB:RecordNotFound;n=1;', Log.Get(), 'H_MH_Get');
    end;
    [Test]
    [HandlerFunctions('H_AGet')]
    procedure H_AC_Get()
    var L: TestPage "P6H Launch";
    begin
        Clean(); L.OpenEdit(); L.GoAGet.Invoke();
        S('n', Cnt.Get());
        Assert.AreEqual('h=M;text=The P6 Aux does not exist. Identification fields and values: No.=''NOPE'';textx=The P6 Aux does not exist. Identification fields and values: <redacted>;code=DB:RecordNotFound;n=2;', Log.Get(), 'H_AC_Get');
    end;

    local procedure P6Stored()
    var Row: Record "P6 Row";
    begin
        if Row.IsEmpty() then begin Row."No." := 'S1'; Row.Insert(); end;
        Commit();
    end;
    [PageHandler] procedure PH_ATf(var P: TestPage "P6H ATf") begin S('h', 'P'); end;
    [TryFunction] local procedure Try_ATf() var P: TestPage "P6H ATf"; begin P.OpenEdit(); end;
    [PageHandler] procedure PH_ADiv(var P: TestPage "P6H ADiv") begin S('h', 'P'); end;
    [TryFunction] local procedure Try_ADiv() var P: TestPage "P6H ADiv"; begin P.OpenEdit(); end;
    [ModalPageHandler] procedure H_AErr(var P: TestPage "P6H AErr") begin S('h', 'M'); Readers(); end;
    [ModalPageHandler] procedure H_AGet(var P: TestPage "P6H AGet") begin S('h', 'M'); Readers(); end;

    local procedure Stable(T: Text): Text
    begin
        // the object name in this text carries a sequence number that differs per run
        if (CopyStr(T, 1, 5) = 'Page ') and (StrPos(T, ' has to close.') > 0) then exit('HASTOCLOSE');
        exit(T);
    end;

}
