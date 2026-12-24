// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/blob/blob-data-type
// Scope: in-scope
// BC versions: 27, 28, 29 (values read on 28.5; 27.5 and 29.0 by corpus CI)
// local object: the cells need their own Blob fields, pages and procedures; no shared fixture has them.
// Probe: a record passed by value after it got its Blob keeps it when the callee writes 'zz', also where the record was
// filled by a page, is a local of a page action, a named return value or the Rec of an OnRun trigger.

table 97650 "LT Y49 Blob Src Row"
{
    fields
    {
        field(1; Key1; Integer) { }
        field(2; Data; Blob) { }
        field(3; Name; Text[30]) { }
    }
    keys { key(PK; Key1) { Clustered = true; } }
}
codeunit 97651 "LT Y49 Blob Src Lib"
{
    procedure W(var R: Record "LT Y49 Blob Src Row"; T: Text)
    var OS: OutStream;
    begin R.Data.CreateOutStream(OS); OS.WriteText(T); end;

    procedure Rd(var R: Record "LT Y49 Blob Src Row"): Text
    var IS: InStream; T: Text;
    begin
        R.Data.CreateInStream(IS); IS.ReadText(T);
        if R.Data.HasValue() then exit('hv:' + T);
        exit('nohv:' + T);
    end;
}
codeunit 97652 "LT Y49 Blob Src Run"
{
    TableNo = "LT Y49 Blob Src Row";
    var L: Codeunit "LT Y49 Blob Src Lib";
    trigger OnRun() begin L.W(Rec, 'alpha'); ByValue(Rec); Error('OBS %1', L.Rd(Rec)); end;
    local procedure ByValue(R: Record "LT Y49 Blob Src Row") begin L.W(R, 'zz'); end;
}
page 97650 "LT Y49 Blob Src List"
{
    PageType = List;
    SourceTable = "LT Y49 Blob Src Row";
    UsageCategory = None;
    layout { area(Content) { repeater(G) { field(Key1; Rec.Key1) { } field(Name; Rec.Name) { } } } }
    actions
    {
        area(Processing)
        {
            action(Sel)
            { ApplicationArea = All;
                trigger OnAction()
                var S: Record "LT Y49 Blob Src Row";
                begin CurrPage.SetSelectionFilter(S); Clear(S.Data); L.W(S, 'beta'); ByValue(S); Error('OBS %1', L.Rd(S)); end;
            }
            action(Base)
            { ApplicationArea = All;
                trigger OnAction()
                var S: Record "LT Y49 Blob Src Row";
                begin L.W(S, 'beta'); ByValue(S); Error('OBS %1', L.Rd(S)); end;
            }
        }
    }
    var L: Codeunit "LT Y49 Blob Src Lib";
    local procedure ByValue(R: Record "LT Y49 Blob Src Row") begin L.W(R, 'zz'); end;
}
codeunit 97653 "LT Y49 Blob Src Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT Y49 Blob Src Lib";

    local procedure ByValue(R: Record "LT Y49 Blob Src Row") begin L.W(R, 'zz'); end;
    local procedure Seed() var R: Record "LT Y49 Blob Src Row"; begin R.DeleteAll(); R.Key1 := 1; R.Name := 'one'; R.Insert(); end;
    local procedure Make() R: Record "LT Y49 Blob Src Row" begin L.W(R, 'alpha'); ByValue(R); Error('OBS %1', L.Rd(R)); end;

    [Test]
    procedure F00_Baseline_WrittenByValue()
    begin
        asserterror BodyF00();
        Check('OBS hv:alpha');
    end;

    local procedure BodyF00()
    var Src: Record "LT Y49 Blob Src Row";
    begin L.W(Src, 'alpha'); ByValue(Src); Error('OBS %1', L.Rd(Src)); end;

    [Test] [HandlerFunctions('ListOK')]
    procedure F10_PageRunModalLookup_ClearWrite_ByValue()
    begin
        asserterror BodyF10();
        Check('OBS hv:beta one');
    end;

    local procedure BodyF10()
    var Src: Record "LT Y49 Blob Src Row";
    begin Seed(); if Page.RunModal(Page::"LT Y49 Blob Src List", Src) = Action::LookupOK then; Clear(Src.Data); L.W(Src, 'beta'); ByValue(Src); Error('OBS %1 %2', L.Rd(Src), Src.Name); end;

    [ModalPageHandler] procedure ListOK(var TP: TestPage "LT Y49 Blob Src List") begin TP.First(); TP.OK().Invoke(); end;

    [Test]
    procedure F12_PageSetSelectionFilter_ClearWrite_ByValue()
    begin
        asserterror BodyF12();
        Check('OBS hv:beta');
    end;

    local procedure BodyF12()
    var TP: TestPage "LT Y49 Blob Src List";
    begin Seed(); TP.OpenView(); TP.First(); TP.Sel.Invoke(); end;

    [Test]
    procedure F15_PageLocalBaseline()
    begin
        asserterror BodyF15();
        Check('OBS hv:beta');
    end;

    local procedure BodyF15()
    var TP: TestPage "LT Y49 Blob Src List";
    begin Seed(); TP.OpenView(); TP.First(); TP.Base.Invoke(); end;

    [Test]
    procedure F22_NamedReturnValue_ByValue()
    begin
        asserterror BodyF22();
        Check('OBS hv:alpha');
    end;

    local procedure BodyF22()
    begin Make(); end;

    [Test]
    procedure F23_CodeunitRunRec_ByValueInside()
    begin
        asserterror BodyF23();
        Check('OBS hv:alpha');
    end;

    local procedure BodyF23()
    var Src: Record "LT Y49 Blob Src Row";
    begin Codeunit.Run(Codeunit::"LT Y49 Blob Src Run", Src); end;

    local procedure Check(Want: Text)
    begin
        if GetLastErrorText() <> Want then
            Error('got %1', GetLastErrorText());
    end;
}
