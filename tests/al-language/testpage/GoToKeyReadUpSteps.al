// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: table 75572 of GoToKeyReadUpMatrix.al; own log codeunit 75577 and list page 75578 (copies of that file's log and page, because a SingleInstance log may belong to one test codeunit only); Probe Observer 69160 (support app)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: TestPage moves on the modal list of GoToKeyReadUpMatrix.al (sorted descending in a key other than the primary key; opens on its last row) after a first GoToKey, for
//   30 and 60 rows. A test runs a script of moves (G:<key> = GoToKey, N = Next, P = Previous, F = First, L = Last) and records for every move the result, the read log and the key
//   the TestPage stands on. Rows are D01 (last row of the view) to Dnn (first row).
// BC versions: 27, 28, 29
// local object: own log codeunit 75577 and list page 75578 (a SingleInstance log may belong to one test codeunit only); depends on table 75572 of GoToKeyReadUpMatrix.al (cross-file dependency, both files ship together).

codeunit 75577 "GTK Step Log"
{
    SingleInstance = true;

    var
        Entries: List of [Text];
        Wanted: Code[20];
        Second: Code[20];
        NextAfter: Boolean;

    procedure Add(Line: Text)
    begin
        Entries.Add(Line);
    end;

    procedure Setup(NewWanted: Code[20]; NewSecond: Code[20]; DoNext: Boolean)
    begin
        Wanted := NewWanted;
        Second := NewSecond;
        NextAfter := DoNext;
        Clear(Entries);
    end;

    procedure WantedNo(): Code[20]
    begin
        exit(Wanted);
    end;

    procedure SecondNo(): Code[20]
    begin
        exit(Second);
    end;

    procedure WantNext(): Boolean
    begin
        exit(NextAfter);
    end;

    procedure Take() Result: Text
    var
        E: Text;
        Prev: Text;
        Cnt: Integer;
    begin
        foreach E in Entries do
            if E = Prev then
                Cnt += 1
            else begin
                Flush(Result, Prev, Cnt);
                Prev := E;
                Cnt := 1;
            end;
        Flush(Result, Prev, Cnt);
        Clear(Entries);
    end;

    local procedure Flush(var Result: Text; E: Text; Cnt: Integer)
    begin
        if Cnt = 0 then
            exit;
        if Result <> '' then
            Result += ',';
        Result += E;
        if Cnt > 1 then
            Result += '*' + Format(Cnt);
    end;
}

page 75578 "GTK Step Docs"
{
    PageType = List;
    SourceTable = "GTK Doc";
    SourceTableView = sorting("Posting Date") order(descending);
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(PostingDate; Rec."Posting Date") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "GTK Step Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "GTK Step Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

codeunit 75576 "GTK Steps Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Script: Text;

    local procedure Seed(Rows: Integer)
    var
        Doc: Record "GTK Doc";
        i: Integer;
    begin
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>');
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    local procedure Run(Rows: Integer; NewScript: Text)
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Step Log";
    begin
        Seed(Rows);
        Log.Setup('', '', false);
        Script := NewScript;
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Step Docs", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [ModalPageHandler]
    procedure StepHandler(var Docs: TestPage "GTK Step Docs")
    var
        Log: Codeunit "GTK Step Log";
        Move: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('opening log', Log.Take());
        foreach Move in Script.Split('|') do begin
            i += 1;
            case CopyStr(Move, 1, 1) of
                'G':
                    Moved := Docs.GoToKey(CopyStr(Move, 3));
                'N':
                    Moved := Docs.Next();
                'P':
                    Moved := Docs.Previous();
                'F':
                    Moved := Docs.First();
                'L':
                    Moved := Docs.Last();
            end;
            Observer.Observe(Format(i) + ' ' + Move, Format(Moved));
            Observer.Observe(Format(i) + ' log', Log.Take());
            Observer.Observe(Format(i) + ' current', Docs.No.Value());
        end;
        Docs.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_N()
    begin
        Run(30, 'G:D15|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_P()
    begin
        Run(30, 'G:D15|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D16*3,C:D16');
        Observer.Expect('2 current', 'D16');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_F()
    begin
        Run(30, 'G:D15|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_L()
    begin
        Run(30, 'G:D15|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GS()
    begin
        Run(30, 'G:D15|G:D15');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D15', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('2 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GM()
    begin
        Run(30, 'G:D15|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D15*3,C:D15');
        Observer.Expect('2 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GB()
    begin
        Run(30, 'G:D15|G:D12');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D12', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12');
        Observer.Expect('2 current', 'D12');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D12');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GB1()
    begin
        Run(30, 'G:D15|G:D14');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D14', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GBL()
    begin
        Run(30, 'G:D15|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GA()
    begin
        Run(30, 'G:D15|G:D18');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D18', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18');
        Observer.Expect('2 current', 'D18');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D18');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GA1()
    begin
        Run(30, 'G:D15|G:D16');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D16', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16');
        Observer.Expect('2 current', 'D16');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GAF()
    begin
        Run(30, 'G:D15|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_N()
    begin
        Run(30, 'G:D15|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D13*3,C:D13');
        Observer.Expect('3 current', 'D13');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D13');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_P()
    begin
        Run(30, 'G:D15|N|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_F()
    begin
        Run(30, 'G:D15|N|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_L()
    begin
        Run(30, 'G:D15|N|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GS()
    begin
        Run(30, 'G:D15|N|G:D14');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D14', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14');
        Observer.Expect('3 current', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GM()
    begin
        Run(30, 'G:D15|N|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D14*3,C:D14');
        Observer.Expect('3 current', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GB()
    begin
        Run(30, 'G:D15|N|G:D11');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D11', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11');
        Observer.Expect('3 current', 'D11');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D11');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GB1()
    begin
        Run(30, 'G:D15|N|G:D13');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D13', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13');
        Observer.Expect('3 current', 'D13');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D13');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GBL()
    begin
        Run(30, 'G:D15|N|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GA()
    begin
        Run(30, 'G:D15|N|G:D17');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D17', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17');
        Observer.Expect('3 current', 'D17');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D17');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GA1()
    begin
        Run(30, 'G:D15|N|G:D15');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D15', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GAF()
    begin
        Run(30, 'G:D15|N|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_N()
    begin
        Run(30, 'G:D01|G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_P()
    begin
        Run(30, 'G:D01|G:D30|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_F()
    begin
        Run(30, 'G:D01|G:D30|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_L()
    begin
        Run(30, 'G:D01|G:D30|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GS()
    begin
        Run(30, 'G:D01|G:D30|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GM()
    begin
        Run(30, 'G:D01|G:D30|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GB()
    begin
        Run(30, 'G:D01|G:D30|G:D27');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D27', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27');
        Observer.Expect('3 current', 'D27');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D27');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GB1()
    begin
        Run(30, 'G:D01|G:D30|G:D29');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D29', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GBL()
    begin
        Run(30, 'G:D01|G:D30|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_N()
    begin
        Run(30, 'G:D15|G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_P()
    begin
        Run(30, 'G:D15|G:D30|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_F()
    begin
        Run(30, 'G:D15|G:D30|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_L()
    begin
        Run(30, 'G:D15|G:D30|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GS()
    begin
        Run(30, 'G:D15|G:D30|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GM()
    begin
        Run(30, 'G:D15|G:D30|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GB()
    begin
        Run(30, 'G:D15|G:D30|G:D27');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D27', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27');
        Observer.Expect('3 current', 'D27');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D27');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GB1()
    begin
        Run(30, 'G:D15|G:D30|G:D29');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D29', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GBL()
    begin
        Run(30, 'G:D15|G:D30|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_N()
    begin
        Run(30, 'G:Z999|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 N', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_P()
    begin
        Run(30, 'G:Z999|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D02*3,C:D02');
        Observer.Expect('2 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_F()
    begin
        Run(30, 'G:Z999|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_L()
    begin
        Run(30, 'G:Z999|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GS()
    begin
        Run(30, 'G:Z999|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GM()
    begin
        Run(30, 'G:Z999|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GA()
    begin
        Run(30, 'G:Z999|G:D04');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D04', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04');
        Observer.Expect('2 current', 'D04');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D04');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GA1()
    begin
        Run(30, 'G:Z999|G:D02');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D02', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02');
        Observer.Expect('2 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GAF()
    begin
        Run(30, 'G:Z999|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_N()
    begin
        Run(30, 'G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_P()
    begin
        Run(30, 'G:D30|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 P', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_F()
    begin
        Run(30, 'G:D30|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_L()
    begin
        Run(30, 'G:D30|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GS()
    begin
        Run(30, 'G:D30|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GM()
    begin
        Run(30, 'G:D30|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GB()
    begin
        Run(30, 'G:D30|G:D27');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D27', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27');
        Observer.Expect('2 current', 'D27');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D27');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GB1()
    begin
        Run(30, 'G:D30|G:D29');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D29', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GBL()
    begin
        Run(30, 'G:D30|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_N()
    begin
        Run(60, 'G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_P()
    begin
        Run(60, 'G:D30|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D31*3,C:D31');
        Observer.Expect('2 current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_F()
    begin
        Run(60, 'G:D30|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_L()
    begin
        Run(60, 'G:D30|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GS()
    begin
        Run(60, 'G:D30|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GM()
    begin
        Run(60, 'G:D30|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GB()
    begin
        Run(60, 'G:D30|G:D27');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D27', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27');
        Observer.Expect('2 current', 'D27');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D27');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GB1()
    begin
        Run(60, 'G:D30|G:D29');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D29', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GBL()
    begin
        Run(60, 'G:D30|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GA()
    begin
        Run(60, 'G:D30|G:D33');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D33', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33');
        Observer.Expect('2 current', 'D33');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D33');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GA1()
    begin
        Run(60, 'G:D30|G:D31');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D31', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31');
        Observer.Expect('2 current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GAF()
    begin
        Run(60, 'G:D30|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_N()
    begin
        Run(60, 'G:D30|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D28*3,C:D28');
        Observer.Expect('3 current', 'D28');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D28');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_P()
    begin
        Run(60, 'G:D30|N|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_F()
    begin
        Run(60, 'G:D30|N|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_L()
    begin
        Run(60, 'G:D30|N|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GS()
    begin
        Run(60, 'G:D30|N|G:D29');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D29', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GM()
    begin
        Run(60, 'G:D30|N|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GB()
    begin
        Run(60, 'G:D30|N|G:D26');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D26', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26');
        Observer.Expect('3 current', 'D26');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D26');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GB1()
    begin
        Run(60, 'G:D30|N|G:D28');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D28', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28');
        Observer.Expect('3 current', 'D28');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D28');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GBL()
    begin
        Run(60, 'G:D30|N|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GA()
    begin
        Run(60, 'G:D30|N|G:D32');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D32', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32');
        Observer.Expect('3 current', 'D32');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D32');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GA1()
    begin
        Run(60, 'G:D30|N|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GAF()
    begin
        Run(60, 'G:D30|N|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D60', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_N()
    begin
        Run(60, 'G:D01|G:D60|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_P()
    begin
        Run(60, 'G:D01|G:D60|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_F()
    begin
        Run(60, 'G:D01|G:D60|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_L()
    begin
        Run(60, 'G:D01|G:D60|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GS()
    begin
        Run(60, 'G:D01|G:D60|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D60', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GM()
    begin
        Run(60, 'G:D01|G:D60|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D60*3,C:D60');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GB()
    begin
        Run(60, 'G:D01|G:D60|G:D57');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D57', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57');
        Observer.Expect('3 current', 'D57');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D57');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GB1()
    begin
        Run(60, 'G:D01|G:D60|G:D59');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D59', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GBL()
    begin
        Run(60, 'G:D01|G:D60|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_N()
    begin
        Run(60, 'G:D30|G:D60|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_P()
    begin
        Run(60, 'G:D30|G:D60|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_F()
    begin
        Run(60, 'G:D30|G:D60|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_L()
    begin
        Run(60, 'G:D30|G:D60|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 L', 'Yes');
        Observer.Expect('3 log', 'R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GS()
    begin
        Run(60, 'G:D30|G:D60|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D60', 'Yes');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GM()
    begin
        Run(60, 'G:D30|G:D60|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:Z999', 'No');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D60*3,C:D60');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GB()
    begin
        Run(60, 'G:D30|G:D60|G:D57');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D57', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57');
        Observer.Expect('3 current', 'D57');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D57');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GB1()
    begin
        Run(60, 'G:D30|G:D60|G:D59');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D59', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GBL()
    begin
        Run(60, 'G:D30|G:D60|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_N()
    begin
        Run(60, 'G:Z999|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 N', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_P()
    begin
        Run(60, 'G:Z999|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D02*3,C:D02');
        Observer.Expect('2 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_F()
    begin
        Run(60, 'G:Z999|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_L()
    begin
        Run(60, 'G:Z999|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GS()
    begin
        Run(60, 'G:Z999|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GM()
    begin
        Run(60, 'G:Z999|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GA()
    begin
        Run(60, 'G:Z999|G:D04');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D04', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04');
        Observer.Expect('2 current', 'D04');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D04');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GA1()
    begin
        Run(60, 'G:Z999|G:D02');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D02', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02');
        Observer.Expect('2 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GAF()
    begin
        Run(60, 'G:Z999|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_N()
    begin
        Run(60, 'G:D60|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D59*3,C:D59');
        Observer.Expect('2 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_P()
    begin
        Run(60, 'G:D60|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 P', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_F()
    begin
        Run(60, 'G:D60|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_L()
    begin
        Run(60, 'G:D60|L');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GS()
    begin
        Run(60, 'G:D60|G:D60');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GM()
    begin
        Run(60, 'G:D60|G:Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 G:Z999', 'No');
        Observer.Expect('2 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01,R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GB()
    begin
        Run(60, 'G:D60|G:D57');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 G:D57', 'Yes');
        Observer.Expect('2 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57');
        Observer.Expect('2 current', 'D57');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D57');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GB1()
    begin
        Run(60, 'G:D60|G:D59');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 G:D59', 'Yes');
        Observer.Expect('2 log', 'R:D59*3,C:D59');
        Observer.Expect('2 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GBL()
    begin
        Run(60, 'G:D60|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 G:D01', 'Yes');
        Observer.Expect('2 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_01()
    begin
        Run(30, 'G:D15|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D13*3,C:D13');
        Observer.Expect('3 current', 'D13');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D13');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_02()
    begin
        Run(30, 'G:D15|N|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_03()
    begin
        Run(30, 'G:D15|N|G:D10');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D10', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('3 current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_04()
    begin
        Run(30, 'G:D15|N|G:D20');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 G:D20', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20');
        Observer.Expect('3 current', 'D20');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_05()
    begin
        Run(30, 'G:D15|G:D10|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D10', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('2 current', 'D10');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D09*3,C:D09');
        Observer.Expect('3 current', 'D09');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D09');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_06()
    begin
        Run(30, 'G:D15|G:D10|G:D06');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D10', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('2 current', 'D10');
        Observer.Expect('3 G:D06', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06');
        Observer.Expect('3 current', 'D06');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D06');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_07()
    begin
        Run(30, 'G:D15|G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_08()
    begin
        Run(30, 'G:D15|G:D30|G:D15');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D15', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_09()
    begin
        Run(30, 'G:Z999|N|G:D15');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 N', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('3 G:D15', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_10()
    begin
        Run(30, 'G:Z999|G:D15|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D15', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('2 current', 'D15');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D14*3,C:D14');
        Observer.Expect('3 current', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_11()
    begin
        Run(30, 'G:D30|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D28*3,C:D28');
        Observer.Expect('3 current', 'D28');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D28');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_12()
    begin
        Run(30, 'G:D15|P|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D16*3,C:D16');
        Observer.Expect('2 current', 'D16');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D15*3,C:D15');
        Observer.Expect('3 current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_13()
    begin
        Run(30, 'G:D15|F|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_14()
    begin
        Run(30, 'G:D15|L|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D02*3,C:D02');
        Observer.Expect('3 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_15()
    begin
        Run(30, 'G:D01|G:D30|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_16()
    begin
        Run(30, 'G:D15|N|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D14*3,C:D14');
        Observer.Expect('2 current', 'D14');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_17()
    begin
        Run(30, 'G:D15|G:D30|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D15', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('1 current', 'D15');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_01()
    begin
        Run(60, 'G:D30|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D28*3,C:D28');
        Observer.Expect('3 current', 'D28');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D28');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_02()
    begin
        Run(60, 'G:D30|N|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_03()
    begin
        Run(60, 'G:D30|N|G:D25');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D25', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25');
        Observer.Expect('3 current', 'D25');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D25');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_04()
    begin
        Run(60, 'G:D30|N|G:D35');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 G:D35', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35');
        Observer.Expect('3 current', 'D35');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D35');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_05()
    begin
        Run(60, 'G:D30|G:D25|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D25', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25');
        Observer.Expect('2 current', 'D25');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D24*3,C:D24');
        Observer.Expect('3 current', 'D24');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D24');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_06()
    begin
        Run(60, 'G:D30|G:D25|G:D21');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D25', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25');
        Observer.Expect('2 current', 'D25');
        Observer.Expect('3 G:D21', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('3 current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_07()
    begin
        Run(60, 'G:D30|G:D60|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_08()
    begin
        Run(60, 'G:D30|G:D60|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_09()
    begin
        Run(60, 'G:Z999|N|G:D30');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 N', 'No');
        Observer.Expect('2 log', '');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('3 G:D30', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_10()
    begin
        Run(60, 'G:Z999|G:D30|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:Z999', 'No');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D30', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('2 current', 'D30');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D29*3,C:D29');
        Observer.Expect('3 current', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_11()
    begin
        Run(60, 'G:D60|N|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D60', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('1 current', 'D60');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D59*3,C:D59');
        Observer.Expect('2 current', 'D59');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D58*3,C:D58');
        Observer.Expect('3 current', 'D58');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D58');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_12()
    begin
        Run(60, 'G:D30|P|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 P', 'Yes');
        Observer.Expect('2 log', 'R:D31*3,C:D31');
        Observer.Expect('2 current', 'D31');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D30*3,C:D30');
        Observer.Expect('3 current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_13()
    begin
        Run(60, 'G:D30|F|N');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 F', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 N', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59');
        Observer.Expect('3 current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_14()
    begin
        Run(60, 'G:D30|L|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 L', 'Yes');
        Observer.Expect('2 log', 'R:D01*3,C:D01');
        Observer.Expect('2 current', 'D01');
        Observer.Expect('3 P', 'Yes');
        Observer.Expect('3 log', 'R:D02*3,C:D02');
        Observer.Expect('3 current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_15()
    begin
        Run(60, 'G:D01|G:D60|G:D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D01', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('1 current', 'D01');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 G:D01', 'Yes');
        Observer.Expect('3 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('3 current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_16()
    begin
        Run(60, 'G:D30|N|F');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 N', 'Yes');
        Observer.Expect('2 log', 'R:D29*3,C:D29');
        Observer.Expect('2 current', 'D29');
        Observer.Expect('3 F', 'Yes');
        Observer.Expect('3 log', 'R:D60*3,C:D60');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_17()
    begin
        Run(60, 'G:D30|G:D60|P');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('1 G:D30', 'Yes');
        Observer.Expect('1 log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('1 current', 'D30');
        Observer.Expect('2 G:D60', 'Yes');
        Observer.Expect('2 log', 'R:D60*3,C:D60');
        Observer.Expect('2 current', 'D60');
        Observer.Expect('3 P', 'No');
        Observer.Expect('3 log', '');
        Observer.Expect('3 current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;
}
