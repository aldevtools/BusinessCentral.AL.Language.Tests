// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-openview-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test and the test codeunit; tables in PageOpenModesR6Support.al.
// Probe (al-runner issues 10768, 10776): an asserterror around the open of a dialog whose OnNewRecord inserts an existing
// record, by route, page shape and body. Where BC finds no error, the asserterror runs in a codeunit whose error is read.

codeunit 77145 "P6I Count"
{
    SingleInstance = true;
    var
        N: Integer;
    procedure Add() begin N += 1; end;
    procedure Get(): Integer begin exit(N); end;
    procedure Reset() begin N := 0; end;
}

codeunit 77146 "P6I Log"
{
    SingleInstance = true;
    var
        Saw: Text;
    procedure S(K: Text; V: Variant) begin Saw += K + '=' + Format(V) + ';'; end;
    procedure Get(): Text begin exit(Saw); end;
    procedure Reset() begin Saw := ''; end;
}

page 77145 "P6I Dlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap';

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }

    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); end;

    var
        Cnt: Codeunit "P6I Count";
}

page 77146 "P6I Rep"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap';

    layout { area(Content) { repeater(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }

    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); end;

    var
        Cnt: Codeunit "P6I Count";
}

page 77147 "P6I Nav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap';

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }

    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(); end;

    var
        Cnt: Codeunit "P6I Count";
}

page 77148 "P6I True"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P6 Row";
    Caption = 'Cap';

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } } } }

    trigger OnNewRecord(BelowxRec: Boolean) var Other: Record "P6 Aux"; begin Cnt.Add(); Other."No." := 'A'; Other.Insert(true); end;

    var
        Cnt: Codeunit "P6I Count";
}

page 77149 "P6I Launch"
{
    PageType = Card;
    ApplicationArea = All;

    layout { area(Content) { group(G) { field(X; X) { ApplicationArea = All; } } } }

    actions
    {
        area(Processing)
        {
            action(GoCreate) { ApplicationArea = All; RunObject = page "P6I Dlg"; RunPageMode = Create; }
            action(GoEdit) { ApplicationArea = All; RunObject = page "P6I Dlg"; RunPageMode = Edit; }
            action(GoView) { ApplicationArea = All; RunObject = page "P6I Dlg"; RunPageMode = View; }
            action(GoDefault) { ApplicationArea = All; RunObject = page "P6I Dlg";  }
            action(GoRepEdit) { ApplicationArea = All; RunObject = page "P6I Rep"; RunPageMode = Edit; }
            action(GoNavEdit) { ApplicationArea = All; RunObject = page "P6I Nav"; RunPageMode = Edit; }
        }
    }

    var
        X: Text;
}

codeunit 77147 "P6I ON_Dlg"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg";
    begin
        asserterror P.OpenNew();
    end;
}

codeunit 77148 "P6I OE_Dlg"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg";
    begin
        asserterror P.OpenEdit();
    end;
}

codeunit 77149 "P6I OV_Dlg"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg";
    begin
        asserterror P.OpenView();
    end;
}

codeunit 77172 "P6I TR_Dlg"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Pg: Page "P6I Dlg";
    begin
        P.Trap(); asserterror Pg.Run();
    end;
}

codeunit 77175 "P6I MH_Dlg"
{
    trigger OnRun()
    var
        Pg: Page "P6I Dlg";
    begin
        asserterror Pg.RunModal();
    end;
}

codeunit 77194 "P6I ON_True"
{
    trigger OnRun()
    var
        P: TestPage "P6I True";
    begin
        asserterror P.OpenNew();
    end;
}

codeunit 77195 "P6I PH_Dlg"
{
    trigger OnRun()
    var
        Pg: Page "P6I Dlg";
    begin
        asserterror Pg.Run();
    end;
}

codeunit 77201 "P6I PH_Rep"
{
    trigger OnRun()
    var
        Pg: Page "P6I Rep";
    begin
        asserterror Pg.Run();
    end;
}

codeunit 77235 "P6I PH_Nav"
{
    trigger OnRun()
    var
        Pg: Page "P6I Nav";
    begin
        asserterror Pg.Run();
    end;
}

codeunit 77236 "P6I ON_Rep"
{
    trigger OnRun()
    var
        P: TestPage "P6I Rep";
    begin
        asserterror P.OpenNew();
    end;
}

codeunit 77256 "P6I OE_Rep"
{
    trigger OnRun()
    var
        P: TestPage "P6I Rep";
    begin
        asserterror P.OpenEdit();
    end;
}

codeunit 77257 "P6I MH_Rep"
{
    trigger OnRun()
    var
        Pg: Page "P6I Rep";
    begin
        asserterror Pg.RunModal();
    end;
}

codeunit 77258 "P6I ON_Nav"
{
    trigger OnRun()
    var
        P: TestPage "P6I Nav";
    begin
        asserterror P.OpenNew();
    end;
}

codeunit 77259 "P6I OE_Nav"
{
    trigger OnRun()
    var
        P: TestPage "P6I Nav";
    begin
        asserterror P.OpenEdit();
    end;
}

codeunit 77289 "P6I MH_Nav"
{
    trigger OnRun()
    var
        Pg: Page "P6I Nav";
    begin
        asserterror Pg.RunModal();
    end;
}

codeunit 77290 "P6I AC_GoCreate"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoCreate.Invoke();
    end;
}

codeunit 77291 "P6I AC_GoEdit"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoEdit.Invoke();
    end;
}

codeunit 77292 "P6I AC_GoView"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoView.Invoke();
    end;
}

codeunit 77293 "P6I AC_GoDefault"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoDefault.Invoke();
    end;
}

codeunit 77294 "P6I AC_GoRepEdit"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoRepEdit.Invoke();
    end;
}

codeunit 77295 "P6I AC_GoNavEdit"
{
    trigger OnRun()
    var
        L: TestPage "P6I Launch";
    begin
        L.OpenEdit(); asserterror L.GoNavEdit.Invoke();
    end;
}

codeunit 77296 "P6I MS_BeforeAssign"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin I := 1; P.OpenEdit(); end;
    end;
}

codeunit 77297 "P6I MS_BeforeWrite"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin Row."No." := 'R9'; Row.Insert(); P.OpenEdit(); end;
    end;
}

codeunit 77298 "P6I MS_BeforeRead"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin if Aux.FindFirst() then; P.OpenEdit(); end;
    end;
}

codeunit 77299 "P6I MS_After"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin P.OpenEdit(); I := 1; end;
    end;
}

codeunit 77304 "P6I MS_AfterReadOther"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin P.OpenEdit(); if Row.FindFirst() then; end;
    end;
}

codeunit 77306 "P6I MS_AfterWrite"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin P.OpenEdit(); Row."No." := 'R9'; Row.Insert(); end;
    end;
}

codeunit 77307 "P6I MS_AfterClose"
{
    trigger OnRun()
    var
        P: TestPage "P6I Dlg"; Row: Record "P6 Row"; Aux: Record "P6 Aux"; I: Integer;
    begin
        asserterror begin P.OpenEdit(); P.Close(); end;
    end;
}

codeunit 77308 "P6I Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "P6I Log";
        Cnt: Codeunit "P6I Count";

    [Test]
    procedure ON_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I ON_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'ON_Dlg');
    end;

    [Test]
    procedure OE_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I OE_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'OE_Dlg');
    end;

    [Test]
    procedure OV_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I OV_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'OV_Dlg');
    end;

    [Test]
    procedure TR_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I TR_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'TR_Dlg');
    end;

    [Test]
    [HandlerFunctions('H_MDlg')]
    procedure MH_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MH_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MH_Dlg');
    end;

    [Test]
    procedure ON_True()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I ON_True") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'ON_True');
    end;

    [Test]
    [HandlerFunctions('H_PDlg')]
    procedure PH_Dlg()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I PH_Dlg") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=PDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'PH_Dlg');
    end;

    [Test]
    [HandlerFunctions('H_PRep')]
    procedure PH_Rep()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I PH_Rep") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=PRep;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=2;aux=1;rows=0;', Log.Get(), 'PH_Rep');
    end;

    [Test]
    [HandlerFunctions('H_PNav')]
    procedure PH_Nav()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I PH_Nav") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=PNav;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'PH_Nav');
    end;

    [Test]
    procedure ON_Rep()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I ON_Rep") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=2;aux=1;rows=0;', Log.Get(), 'ON_Rep');
    end;

    [Test]
    procedure OE_Rep()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I OE_Rep") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=2;aux=1;rows=0;', Log.Get(), 'OE_Rep');
    end;

    [Test]
    [HandlerFunctions('H_MRep')]
    procedure MH_Rep()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MH_Rep") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MRep;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=2;aux=1;rows=0;', Log.Get(), 'MH_Rep');
    end;

    [Test]
    procedure ON_Nav()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I ON_Nav") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'ON_Nav');
    end;

    [Test]
    procedure OE_Nav()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I OE_Nav") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'OE_Nav');
    end;

    [Test]
    [HandlerFunctions('H_MNav')]
    procedure MH_Nav()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MH_Nav") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MNav;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MH_Nav');
    end;

    [Test]
    [HandlerFunctions('H_MDlg')]
    procedure AC_GoCreate()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoCreate") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'AC_GoCreate');
    end;

    [Test]
    [HandlerFunctions('H_MDlg')]
    procedure AC_GoEdit()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoEdit") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'AC_GoEdit');
    end;

    [Test]
    [HandlerFunctions('H_MDlg')]
    procedure AC_GoView()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoView") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'AC_GoView');
    end;

    [Test]
    [HandlerFunctions('H_MDlg')]
    procedure AC_GoDefault()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoDefault") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MDlg;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'AC_GoDefault');
    end;

    [Test]
    [HandlerFunctions('H_MRep')]
    procedure AC_GoRepEdit()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoRepEdit") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MRep;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=2;aux=1;rows=0;', Log.Get(), 'AC_GoRepEdit');
    end;

    [Test]
    [HandlerFunctions('H_MNav')]
    procedure AC_GoNavEdit()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I AC_GoNavEdit") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('h=MNav;run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'AC_GoNavEdit');
    end;

    [Test]
    procedure MS_BeforeAssign()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_BeforeAssign") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_BeforeAssign');
    end;

    [Test]
    procedure MS_BeforeWrite()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_BeforeWrite") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=0;aux=1;rows=0;', Log.Get(), 'MS_BeforeWrite');
    end;

    [Test]
    procedure MS_BeforeRead()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_BeforeRead") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_BeforeRead');
    end;

    [Test]
    procedure MS_After()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_After") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_After');
    end;

    [Test]
    procedure MS_AfterReadOther()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_AfterReadOther") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterReadOther');
    end;

    [Test]
    procedure MS_AfterWrite()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_AfterWrite") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterWrite');
    end;

    [Test]
    procedure MS_AfterClose()
    var
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        if Codeunit.Run(Codeunit::"P6I MS_AfterClose") then
            Log.S('run', 'Yes')
        else begin
            Log.S('run', 'No');
            Log.S('text', GetLastErrorText());
            Log.S('code', GetLastErrorCode());
        end;
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('run=No;text=An error was expected inside an ASSERTERROR statement.;code=AssertError;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterClose');
    end;

    [Test]
    procedure MS_AfterError()
    var
        P: TestPage "P6I Dlg";
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        asserterror begin P.OpenEdit(); Error('boom'); end;
        Log.S('text', GetLastErrorText());
        Log.S('code', GetLastErrorCode());
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('text=boom;code=Dialog;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterError');
    end;

    [Test]
    procedure MS_AfterRead()
    var
        P: TestPage "P6I Dlg";
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        asserterror begin P.OpenEdit(); if Aux.FindFirst() then; end;
        Log.S('text', GetLastErrorText());
        Log.S('code', GetLastErrorCode());
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('text=The record in table P6 Aux already exists. Identification fields and values: No.=''A'';code=DB:RecordExists;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterRead');
    end;

    [Test]
    procedure MS_AfterSet()
    var
        P: TestPage "P6I Dlg";
        Aux: Record "P6 Aux";
        Row: Record "P6 Row";
    begin
        Clean();
        asserterror begin P.OpenEdit(); P.NameF.SetValue('v'); end;
        Log.S('text', GetLastErrorText());
        Log.S('code', GetLastErrorCode());
        Log.S('n', Cnt.Get());
        Log.S('aux', Aux.Count());
        Log.S('rows', Row.Count());
        Assert.AreEqual('text=The row does not exist on the TestPage.;code=TestRowNotFound;n=1;aux=1;rows=0;', Log.Get(), 'MS_AfterSet');
    end;

    [ModalPageHandler]
    procedure H_MDlg(var P: TestPage "P6I Dlg")
    begin
        Log.S('h', 'MDlg');
    end;

    [PageHandler]
    procedure H_PDlg(var P: TestPage "P6I Dlg")
    begin
        Log.S('h', 'PDlg');
    end;

    [PageHandler]
    procedure H_PRep(var P: TestPage "P6I Rep")
    begin
        Log.S('h', 'PRep');
    end;

    [PageHandler]
    procedure H_PNav(var P: TestPage "P6I Nav")
    begin
        Log.S('h', 'PNav');
    end;

    [ModalPageHandler]
    procedure H_MRep(var P: TestPage "P6I Rep")
    begin
        Log.S('h', 'MRep');
    end;

    [ModalPageHandler]
    procedure H_MNav(var P: TestPage "P6I Nav")
    begin
        Log.S('h', 'MNav');
    end;

    local procedure Clean()
    var
        Row: Record "P6 Row";
        Aux: Record "P6 Aux";
    begin
        Row.DeleteAll();
        Aux.DeleteAll();
        Aux."No." := 'A';
        Aux.Insert();
        Commit();
        Log.Reset();
        Cnt.Reset();
        ClearLastError();
    end;
}
