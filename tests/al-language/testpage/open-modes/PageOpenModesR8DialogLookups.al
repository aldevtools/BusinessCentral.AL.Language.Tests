// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onnewrecord-page-trigger
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test, their tables and the test codeunit.
// Probe (al-runner issues 10768, 10776): a dialog over a source table whose OnNewRecord fails with a failed lookup (Get of a
// missing row, FindFirst inside a filter that holds no row, FindFirst, FindSet and FindLast of an empty table), by the code that
// opens the dialog. Measured on BC 28.5. Each test collects what it sees into one text and asserts it once.

table 60536 "P8 Aux"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
table 60537 "P8 Row"
{
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
table 60538 "P8 Host Row"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}
table 60539 "P8 Trig"
{
    fields { field(1; "No."; Code[20]) { } }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        State: Codeunit "P8 State";
    begin
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;
}

codeunit 60536 "P8 State"
{
    SingleInstance = true;

    var
        Saw: Text;
        Cls: Text;

    procedure Init(C: Text)
    begin
        Saw := '';
        Cls := C;
    end;

    procedure S(K: Text; V: Text)
    begin
        Saw += K + '=' + V + ';';
    end;

    procedure Readers()
    begin
        S('code', GetLastErrorCode());
        S('text', GetLastErrorText());
        S('textx', GetLastErrorText(true));
    end;

    procedure Get(): Text
    begin
        exit(Saw);
    end;

    procedure Act()
    var
        Aux: Record "P8 Aux";
    begin
        S('new', 'Ran');
        case Cls of
            'Err':
                Error('boom');
            'Find':
                Aux.FindFirst();
            'Get':
                Aux.Get('MISSING');
            'SetE':
                Aux.FindSet();
            'LastE':
                Aux.FindLast();
            'Filt':
                begin
                    Aux.SetRange("No.", 'NONE');
                    Aux.FindFirst();
                end;
        end;
    end;
}

page 60536 "P8 Dlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P8 Row";
    Caption = 'Cap Dlg';

    layout { area(Content) { field(NameF; Rec.Name) { ApplicationArea = All; } } }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        State: Codeunit "P8 State";
    begin
        State.Act();
    end;
}
page 60537 "P8 Dlg List"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "P8 Row";
    Caption = 'Cap Dlg List';

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(NameF; Rec.Name) { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        State: Codeunit "P8 State";
    begin
        State.Act();
    end;
}
page 60538 "P8 Launch"
{
    PageType = Card;
    ApplicationArea = All;

    layout { area(Content) { field(X; X) { ApplicationArea = All; } } }

    actions
    {
        area(Processing)
        {
            action(Cr) { ApplicationArea = All; RunObject = page "P8 Dlg"; RunPageMode = Create; }
            action(CrList) { ApplicationArea = All; RunObject = page "P8 Dlg List"; RunPageMode = Create; }
            action(Ed) { ApplicationArea = All; RunObject = page "P8 Dlg"; RunPageMode = Edit; }
        }
    }

    var
        X: Integer;
}
page 60539 "P8 Host"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Drill; Y)
            {
                ApplicationArea = All;
                Editable = false;

                trigger OnDrillDown()
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
            field(Look; Z)
            {
                ApplicationArea = All;

                trigger OnLookup(var Text: Text): Boolean
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
            field(Assist; W)
            {
                ApplicationArea = All;

                trigger OnAssistEdit()
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(Plain)
            {
                ApplicationArea = All;

                trigger OnAction()
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
        }
    }

    var
        Y: Integer;
        Z: Text;
        W: Text;
}
page 60540 "P8 Host Open"
{
    PageType = Card;
    ApplicationArea = All;

    layout { area(Content) { field(X; X) { ApplicationArea = All; } } }

    var
        X: Integer;

    trigger OnOpenPage()
    var
        State: Codeunit "P8 State";
    begin
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;
}
page 60541 "P8 Host Rec"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "P8 Host Row";

    layout { area(Content) { field("No."; Rec."No.") { ApplicationArea = All; } } }

    trigger OnAfterGetRecord()
    var
        State: Codeunit "P8 State";
    begin
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;
}
page 60542 "P8 Host Val"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "P8 Host Row";

    layout
    {
        area(Content)
        {
            field(Val; X)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
        }
    }

    var
        X: Integer;
}
page 60543 "P8 Host Val0"
{
    PageType = Card;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field(Val; X)
            {
                ApplicationArea = All;

                trigger OnValidate()
                var
                    State: Codeunit "P8 State";
                begin
                    Page.Run(Page::"P8 Dlg");
                    State.S('after', 'Ran');
                end;
            }
        }
    }

    var
        X: Integer;
}
report 60536 "P8 Rep"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    trigger OnPreReport()
    var
        State: Codeunit "P8 State";
    begin
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;
}

codeunit 60537 "P8 Lookup Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        State: Codeunit "P8 State";
        RunShape: Label 'new=Ran;hnd=Ran;name=;nameE=No;after=Ran;', Locked = true;
        OpenShape: Label 'new=Ran;name=;nameE=No;', Locked = true;
        CreateShape: Label 'new=Ran;new=Ran;hnd=Ran;name=;nameE=Yes;ok=Yes;', Locked = true;
        TrapShape: Label 'new=Ran;after=Ran;name=;', Locked = true;
        EditShape: Label 'new=Ran;hnd=Ran;name=;nameE=No;', Locked = true;
        ErrSaw: Label 'code=Dialog:TargetInvocation;text=boom;textx=Use ERROR with a text constant to improve telemetry details;', Locked = true;
        GetSaw: Label 'code=DB:RecordNotFound;text=The P8 Aux does not exist. Identification fields and values: No.=''MISSING'';textx=The P8 Aux does not exist. Identification fields and values: <redacted>;', Locked = true;
        FiltSaw: Label 'code=DB:NothingInsideFilter;text=There is no P8 Aux within the filter.\\Filters: No.: NONE;textx=There is no P8 Aux within the filter.\\Filters: <redacted>;', Locked = true;
        EmptySaw: Label 'code=DB:TableIsEmpty;text=The P8 Aux table is empty.;textx=The P8 Aux table is empty.;', Locked = true;

    local procedure Start(Cls: Text)
    var
        Row: Record "P8 Row";
        Aux: Record "P8 Aux";
        HostRow: Record "P8 Host Row";
        Trig: Record "P8 Trig";
    begin
        Row.DeleteAll();
        Aux.DeleteAll();
        HostRow.DeleteAll();
        Trig.DeleteAll();
        HostRow."No." := 'A';
        HostRow.Insert();
        if Cls = 'Filt' then begin
            Aux."No." := 'THERE';
            Aux.Insert();
        end;
        Commit();
        ClearLastError();
        State.Init(Cls);
    end;

    local procedure Finish(Shape: Text; Tail: Text)
    begin
        State.Readers();
        Assert.AreEqual(Shape + Tail, State.Get(), 'What the test saw');
    end;

    [PageHandler]
    procedure HP(var P: TestPage "P8 Dlg")
    begin
        State.S('hnd', 'Ran');
        State.S('name', P.NameF.Value());
        State.S('nameE', Format(P.NameF.Editable()));
    end;

    [ModalPageHandler]
    procedure HM(var P: TestPage "P8 Dlg")
    begin
        State.S('hnd', 'Ran');
        State.S('name', P.NameF.Value());
        State.S('nameE', Format(P.NameF.Editable()));
    end;

    [ModalPageHandler]
    procedure HML(var P: TestPage "P8 Dlg List")
    begin
        State.S('hnd', 'Ran');
        State.S('name', P.NameF.Value());
        State.S('nameE', Format(P.NameF.Editable()));
    end;

    local procedure OpenOne()
    var
        P: TestPage "P8 Dlg";
    begin
        P.OpenEdit();
        State.S('name', P.NameF.Value());
        State.S('nameE', Format(P.NameF.Editable()));
        P.Close();
    end;

    [TryFunction]
    local procedure TryCreate(var L: TestPage "P8 Launch"; List: Boolean)
    begin
        if List then
            L.CrList.Invoke()
        else
            L.Cr.Invoke();
    end;

    local procedure Create(List: Boolean)
    var
        L: TestPage "P8 Launch";
    begin
        L.OpenEdit();
        State.S('ok', Format(TryCreate(L, List)));
    end;

    local procedure Edit()
    var
        L: TestPage "P8 Launch";
    begin
        L.OpenEdit();
        L.Ed.Invoke();
    end;

    local procedure Trapped()
    var
        P: TestPage "P8 Dlg";
    begin
        P.Trap();
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
        State.S('name', P.NameF.Value());
        P.Close();
    end;

    local procedure RunIt()
    begin
        Page.Run(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;

    local procedure RunModalIt()
    begin
        Page.RunModal(Page::"P8 Dlg");
        State.S('after', 'Ran');
    end;

    local procedure Action()
    var
        H: TestPage "P8 Host";
    begin
        H.OpenEdit();
        H.Plain.Invoke();
    end;

    local procedure DrillDown()
    var
        H: TestPage "P8 Host";
    begin
        H.OpenEdit();
        H.Drill.Drilldown();
    end;

    local procedure Lookup()
    var
        H: TestPage "P8 Host";
    begin
        H.OpenEdit();
        H.Look.Lookup();
    end;

    local procedure AssistEdit()
    var
        H: TestPage "P8 Host";
    begin
        H.OpenEdit();
        H.Assist.AssistEdit();
    end;

    local procedure Validate()
    var
        H: TestPage "P8 Host Val";
    begin
        H.OpenEdit();
        H.Val.SetValue(1);
    end;

    local procedure ValidateNoTable()
    var
        H: TestPage "P8 Host Val0";
    begin
        H.OpenEdit();
        H.Val.SetValue(1);
    end;

    local procedure HostOpen()
    var
        H: TestPage "P8 Host Open";
    begin
        H.OpenEdit();
    end;

    local procedure AfterGet()
    var
        H: TestPage "P8 Host Rec";
    begin
        H.OpenEdit();
    end;

    local procedure TableTrigger()
    var
        Trig: Record "P8 Trig";
    begin
        Trig."No." := 'A';
        Trig.Insert(true);
    end;

    // Get of a missing row
    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Action()
    begin
        Start('Get');
        Action();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Validate()
    begin
        Start('Get');
        Validate();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Val0()
    begin
        Start('Get');
        ValidateNoTable();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Report()
    begin
        Start('Get');
        Report.Run(Report::"P8 Rep", false);
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Table()
    begin
        Start('Get');
        TableTrigger();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_OnOpen()
    begin
        Start('Get');
        HostOpen();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Drill()
    begin
        Start('Get');
        DrillDown();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Lookup()
    begin
        Start('Get');
        Lookup();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Assist()
    begin
        Start('Get');
        AssistEdit();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_AfterGet()
    begin
        Start('Get');
        AfterGet();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    procedure Get_Open()
    begin
        Start('Get');
        OpenOne();
        Finish(OpenShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Get_Create()
    begin
        Start('Get');
        Create(false);
        Finish(CreateShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HML')]
    procedure Get_CreateList()
    begin
        Start('Get');
        Create(true);
        Finish(CreateShape, GetSaw);
    end;

    [Test]
    procedure Get_Trap()
    begin
        Start('Get');
        Trapped();
        Finish(TrapShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Get_Run()
    begin
        Start('Get');
        RunIt();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Get_Modal()
    begin
        Start('Get');
        RunModalIt();
        Finish(RunShape, GetSaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Get_Edit()
    begin
        Start('Get');
        Edit();
        Finish(EditShape, GetSaw);
    end;

    // FindFirst inside a filter that holds no row
    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Action()
    begin
        Start('Filt');
        Action();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Validate()
    begin
        Start('Filt');
        Validate();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Val0()
    begin
        Start('Filt');
        ValidateNoTable();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Report()
    begin
        Start('Filt');
        Report.Run(Report::"P8 Rep", false);
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Table()
    begin
        Start('Filt');
        TableTrigger();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_OnOpen()
    begin
        Start('Filt');
        HostOpen();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Drill()
    begin
        Start('Filt');
        DrillDown();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Lookup()
    begin
        Start('Filt');
        Lookup();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_Assist()
    begin
        Start('Filt');
        AssistEdit();
        Finish(RunShape, FiltSaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Filt_AfterGet()
    begin
        Start('Filt');
        AfterGet();
        Finish(RunShape, FiltSaw);
    end;

    // FindFirst of an empty table
    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Action()
    begin
        Start('Find');
        Action();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Validate()
    begin
        Start('Find');
        Validate();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Val0()
    begin
        Start('Find');
        ValidateNoTable();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Report()
    begin
        Start('Find');
        Report.Run(Report::"P8 Rep", false);
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Table()
    begin
        Start('Find');
        TableTrigger();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_OnOpen()
    begin
        Start('Find');
        HostOpen();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Drill()
    begin
        Start('Find');
        DrillDown();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Lookup()
    begin
        Start('Find');
        Lookup();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Assist()
    begin
        Start('Find');
        AssistEdit();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_AfterGet()
    begin
        Start('Find');
        AfterGet();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    procedure Find_Open()
    begin
        Start('Find');
        OpenOne();
        Finish(OpenShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Find_Create()
    begin
        Start('Find');
        Create(false);
        Finish(CreateShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HML')]
    procedure Find_CreateList()
    begin
        Start('Find');
        Create(true);
        Finish(CreateShape, EmptySaw);
    end;

    [Test]
    procedure Find_Trap()
    begin
        Start('Find');
        Trapped();
        Finish(TrapShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure Find_Run()
    begin
        Start('Find');
        RunIt();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Find_Modal()
    begin
        Start('Find');
        RunModalIt();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure Find_Edit()
    begin
        Start('Find');
        Edit();
        Finish(EditShape, EmptySaw);
    end;

    // FindSet and FindLast of an empty table
    [Test]
    procedure SetE_Open()
    begin
        Start('SetE');
        OpenOne();
        Finish(OpenShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure SetE_Create()
    begin
        Start('SetE');
        Create(false);
        Finish(CreateShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure SetE_Action()
    begin
        Start('SetE');
        Action();
        Finish(RunShape, EmptySaw);
    end;

    [Test]
    procedure LastE_Open()
    begin
        Start('LastE');
        OpenOne();
        Finish(OpenShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HM')]
    procedure LastE_Create()
    begin
        Start('LastE');
        Create(false);
        Finish(CreateShape, EmptySaw);
    end;

    [Test]
    [HandlerFunctions('HP')]
    procedure LastE_Action()
    begin
        Start('LastE');
        Action();
        Finish(RunShape, EmptySaw);
    end;

    // The same Error() as a comparison, from the page without a source table
    [Test]
    [HandlerFunctions('HP')]
    procedure Err_Val0()
    begin
        Start('Err');
        ValidateNoTable();
        Finish(RunShape, ErrSaw);
    end;
}
