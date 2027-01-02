// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testrequestpage/testrequestpage-data-type
// Scope: in-scope
// Fixtures used: ProbeObserver (codeunit 69160); own objects 68865-68870, test codeunit 68872
// local object: the request page and report triggers that write the data item's record, and its option and enum fields, are under test (enums 68865 and 68866, table 68867, codeunit 68868, reports 68869 and 68870).
// Probe: written against a local BC 28.5 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// What TestRequestPage.<data item>.GetFilter reads for Boolean, Option and Enum filters, by where the filter comes from
// (follow-up to the range and SetTableView cases of RptFilters.al):
//   - a filter the request page holds when it opens (OnOpenPage, the record argument, SetTableView, saved values, parameters text)
//   - a filter written by OnInit, OnInitReport or a report procedure
//   - a write to the data item's record after the page is open
//   - SetFilter by the handler, on an empty field and over a filter
// Every reading is Flag|Option|Option with OptionCaption|Enum|Enum with captions. The words for a Boolean follow the session
// language, so the readings show them as {true} and {false}.
// A '... write' reading is what OnValidate, OnInit, OnInitReport or the report procedure reads on the record right after its write;
// it is empty when that code did not run.
// BC versions: 28 (27 and 29 by CI)

enum 68865 "RF7 Mode"
{
    value(10; A) { }
    value(20; B) { }
    value(30; C) { }
}

enum 68866 "RF7 ModeC"
{
    value(0; A) { Caption = 'Cap A'; }
    value(5; B) { Caption = 'Cap B'; }
    value(9; C) { Caption = 'Cap C'; }
}

table 68867 "RF7 Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Flag; Boolean) { }
        field(3; Kind; Option) { OptionMembers = A,B,C; }
        field(4; KindC; Option) { OptionMembers = A,B,C; OptionCaption = 'Cap A,Cap B,Cap C'; }
        field(5; Mode; Enum "RF7 Mode") { }
        field(6; ModeC; Enum "RF7 ModeC") { }
    }

    keys
    {
        key(PK; Id, Flag, Kind, KindC, Mode, ModeC) { Clustered = true; }
    }
}

codeunit 68868 "RF7 Cfg"
{
    SingleInstance = true;

    var
        OpenShape, OpenWriter, InitShape, RepShape, ValShape, ValWriter : Integer;
        Body, One, TextFilter, Written : Text;
        TextField: Integer;

    procedure Reset()
    begin
        OpenShape := 0;
        OpenWriter := 0;
        InitShape := 0;
        RepShape := 0;
        ValShape := 0;
        ValWriter := 0;
        Body := '';
        Written := '';
        One := '';
        TextFilter := '';
        TextField := 0;
    end;

    procedure Open(Shape: Integer; Writer: Integer)
    begin
        OpenShape := Shape;
        OpenWriter := Writer;
    end;

    procedure Val(Shape: Integer; Writer: Integer)
    begin
        ValShape := Shape;
        ValWriter := Writer;
    end;

    procedure Init(Shape: Integer)
    begin
        InitShape := Shape;
    end;

    procedure Rep(Shape: Integer)
    begin
        RepShape := Shape;
    end;

    procedure OpenText(NewField: Integer; NewFilter: Text)
    begin
        TextField := NewField;
        TextFilter := NewFilter;
    end;

    procedure TakeOne(): Text
    begin
        exit(One);
    end;

    procedure OnOpen(var Row: Record "RF7 Row")
    var
        RecRef: RecordRef;
    begin
        if TextFilter <> '' then begin
            RecRef.GetTable(Row);
            RecRef.Field(TextField).SetFilter(TextFilter);
            RecRef.SetTable(Row);
        end;
        if OpenShape <> 0 then
            Write(Row, OpenShape, OpenWriter);
    end;

    procedure OnValidate(var Row: Record "RF7 Row")
    begin
        if ValShape <> 0 then begin
            Write(Row, ValShape, ValWriter);
            Note(Row);
        end;
    end;

    procedure OnInit(var Row: Record "RF7 Row")
    begin
        if InitShape <> 0 then begin
            Write(Row, InitShape, 0);
            Note(Row);
        end;
    end;

    procedure OnInitReport(var Row: Record "RF7 Row")
    begin
        if RepShape <> 0 then begin
            Write(Row, RepShape, 0);
            Note(Row);
        end;
    end;

    // What the writing trigger or procedure reads on the record right after its write; empty when it did not run.
    procedure Note(var Row: Record "RF7 Row")
    begin
        Written := Words(Row.GetFilter(Flag)) + '|' + Row.GetFilter(Kind) + '|' + Row.GetFilter(KindC) + '|' + Row.GetFilter(Mode) + '|' + Row.GetFilter(ModeC);
    end;

    procedure TakeWritten() Result: Text
    begin
        Result := Written;
        Written := '';
    end;

    procedure SetBody(var Row: Record "RF7 Row")
    var
        RecRef: RecordRef;
    begin
        if TextField <> 0 then begin
            RecRef.GetTable(Row);
            One := Words(RecRef.Field(TextField).GetFilter());
        end;
        Body := Words(Row.GetFilter(Flag)) + '|' + Row.GetFilter(Kind) + '|' + Row.GetFilter(KindC) + '|' + Row.GetFilter(Mode) + '|' + Row.GetFilter(ModeC);
    end;

    procedure TakeBody() Result: Text
    begin
        Result := Body;
        Body := '';
    end;

    procedure Words(Filter: Text): Text
    begin
        exit(Filter.Replace(Format(true), '{true}').Replace(Format(false), '{false}'));
    end;

    // Writer: 0 SetRange or SetFilter with values, 1 SetFilter with member names, 2 SetFilter with captions, 3 SetView text,
    // 4 SetView(GetView()), 5 SetView(GetView(false)), 6 Copy, 7 CopyFilters, 8 FieldRef and SetTable, 9 SetRecFilter.
    // Shape: 1 one value, 2 a..b, 3 a|b, 4 <>a.
    procedure Write(var Row: Record "RF7 Row"; Shape: Integer; Writer: Integer)
    var
        Other: Record "RF7 Row";
        RecRef: RecordRef;
    begin
        case Writer of
            0:
                Values(Row, Shape);
            1:
                Names(Row, Shape);
            2:
                Captions(Row, Shape);
            3:
                View(Row, Shape);
            4:
                begin
                    Values(Other, Shape);
                    Row.SetView(Other.GetView());
                end;
            5:
                begin
                    Values(Other, Shape);
                    Row.SetView(Other.GetView(false));
                end;
            6:
                begin
                    Values(Other, Shape);
                    Row.Copy(Other);
                end;
            7:
                begin
                    Values(Other, Shape);
                    Row.CopyFilters(Other);
                end;
            8:
                begin
                    RecRef.GetTable(Row);
                    Refs(RecRef, Shape);
                    RecRef.SetTable(Row);
                end;
            9:
                begin
                    Row.Flag := true;
                    Row.Kind := Row.Kind::B;
                    Row.KindC := Row.KindC::B;
                    Row.Mode := Enum::"RF7 Mode"::B;
                    Row.ModeC := Enum::"RF7 ModeC"::B;
                    Row.SetRecFilter();
                end;
        end;
    end;

    local procedure Values(var Row: Record "RF7 Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    Row.SetRange(Flag, true);
                    Row.SetRange(Kind, Row.Kind::B);
                    Row.SetRange(KindC, Row.KindC::B);
                    Row.SetRange(Mode, Enum::"RF7 Mode"::B);
                    Row.SetRange(ModeC, Enum::"RF7 ModeC"::B);
                end;
            2:
                begin
                    Row.SetRange(Flag, false, true);
                    Row.SetRange(Kind, Row.Kind::A, Row.Kind::B);
                    Row.SetRange(KindC, Row.KindC::A, Row.KindC::B);
                    Row.SetRange(Mode, Enum::"RF7 Mode"::A, Enum::"RF7 Mode"::B);
                    Row.SetRange(ModeC, Enum::"RF7 ModeC"::A, Enum::"RF7 ModeC"::B);
                end;
            3:
                begin
                    Row.SetFilter(Flag, '%1|%2', false, true);
                    Row.SetFilter(Kind, '%1|%2', Row.Kind::B, Row.Kind::C);
                    Row.SetFilter(KindC, '%1|%2', Row.KindC::B, Row.KindC::C);
                    Row.SetFilter(Mode, '%1|%2', Enum::"RF7 Mode"::B, Enum::"RF7 Mode"::C);
                    Row.SetFilter(ModeC, '%1|%2', Enum::"RF7 ModeC"::B, Enum::"RF7 ModeC"::C);
                end;
            4:
                begin
                    Row.SetFilter(Flag, '<>%1', false);
                    Row.SetFilter(Kind, '<>%1', Row.Kind::A);
                    Row.SetFilter(KindC, '<>%1', Row.KindC::A);
                    Row.SetFilter(Mode, '<>%1', Enum::"RF7 Mode"::A);
                    Row.SetFilter(ModeC, '<>%1', Enum::"RF7 ModeC"::A);
                end;
        end;
    end;

    local procedure Names(var Row: Record "RF7 Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    Row.SetFilter(Flag, 'true');
                    Row.SetFilter(Kind, 'B');
                    Row.SetFilter(KindC, 'B');
                    Row.SetFilter(Mode, 'B');
                    Row.SetFilter(ModeC, 'B');
                end;
            2:
                begin
                    Row.SetFilter(Flag, 'false..true');
                    Row.SetFilter(Kind, 'A..B');
                    Row.SetFilter(KindC, 'A..B');
                    Row.SetFilter(Mode, 'A..B');
                    Row.SetFilter(ModeC, 'A..B');
                end;
            3:
                begin
                    Row.SetFilter(Flag, 'false|true');
                    Row.SetFilter(Kind, 'B|C');
                    Row.SetFilter(KindC, 'B|C');
                    Row.SetFilter(Mode, 'B|C');
                    Row.SetFilter(ModeC, 'B|C');
                end;
            4:
                begin
                    Row.SetFilter(Flag, '<>false');
                    Row.SetFilter(Kind, '<>A');
                    Row.SetFilter(KindC, '<>A');
                    Row.SetFilter(Mode, '<>A');
                    Row.SetFilter(ModeC, '<>A');
                end;
        end;
    end;

    local procedure Captions(var Row: Record "RF7 Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    Row.SetFilter(Flag, 'true');
                    Row.SetFilter(Kind, 'B');
                    Row.SetFilter(KindC, 'Cap B');
                    Row.SetFilter(Mode, 'B');
                    Row.SetFilter(ModeC, 'Cap B');
                end;
            2:
                begin
                    Row.SetFilter(Flag, 'false..true');
                    Row.SetFilter(Kind, 'A..B');
                    Row.SetFilter(KindC, 'Cap A..Cap B');
                    Row.SetFilter(Mode, 'A..B');
                    Row.SetFilter(ModeC, 'Cap A..Cap B');
                end;
            3:
                begin
                    Row.SetFilter(Flag, 'false|true');
                    Row.SetFilter(Kind, 'B|C');
                    Row.SetFilter(KindC, 'Cap B|Cap C');
                    Row.SetFilter(Mode, 'B|C');
                    Row.SetFilter(ModeC, 'Cap B|Cap C');
                end;
            4:
                begin
                    Row.SetFilter(Flag, '<>false');
                    Row.SetFilter(Kind, '<>A');
                    Row.SetFilter(KindC, '<>Cap A');
                    Row.SetFilter(Mode, '<>A');
                    Row.SetFilter(ModeC, '<>Cap A');
                end;
        end;
    end;

    local procedure View(var Row: Record "RF7 Row"; Shape: Integer)
    begin
        case Shape of
            1:
                begin
                    Row.SetView('WHERE(Flag=FILTER(true),Kind=FILTER(B),KindC=FILTER(B),Mode=FILTER(B),ModeC=FILTER(B))');
                end;
            2:
                begin
                    Row.SetView('WHERE(Flag=FILTER(false..true),Kind=FILTER(A..B),KindC=FILTER(A..B),Mode=FILTER(A..B),ModeC=FILTER(A..B))');
                end;
            3:
                begin
                    Row.SetView('WHERE(Flag=FILTER(false|true),Kind=FILTER(B|C),KindC=FILTER(B|C),Mode=FILTER(B|C),ModeC=FILTER(B|C))');
                end;
            4:
                begin
                    Row.SetView('WHERE(Flag=FILTER(<>false),Kind=FILTER(<>A),KindC=FILTER(<>A),Mode=FILTER(<>A),ModeC=FILTER(<>A))');
                end;
        end;
    end;

    local procedure Refs(var RecRef: RecordRef; Shape: Integer)
    var
        FldRef: FieldRef;
        Row: Record "RF7 Row";
    begin
        case Shape of
            1:
                begin
                    FldRef := RecRef.Field(2);
                    FldRef.SetRange(true);
                    FldRef := RecRef.Field(3);
                    FldRef.SetRange(Row.Kind::B);
                    FldRef := RecRef.Field(4);
                    FldRef.SetRange(Row.KindC::B);
                    FldRef := RecRef.Field(5);
                    FldRef.SetRange(Enum::"RF7 Mode"::B);
                    FldRef := RecRef.Field(6);
                    FldRef.SetRange(Enum::"RF7 ModeC"::B);
                end;
            2:
                begin
                    FldRef := RecRef.Field(2);
                    FldRef.SetRange(false, true);
                    FldRef := RecRef.Field(3);
                    FldRef.SetRange(Row.Kind::A, Row.Kind::B);
                    FldRef := RecRef.Field(4);
                    FldRef.SetRange(Row.KindC::A, Row.KindC::B);
                    FldRef := RecRef.Field(5);
                    FldRef.SetRange(Enum::"RF7 Mode"::A, Enum::"RF7 Mode"::B);
                    FldRef := RecRef.Field(6);
                    FldRef.SetRange(Enum::"RF7 ModeC"::A, Enum::"RF7 ModeC"::B);
                end;
            3:
                begin
                    FldRef := RecRef.Field(2);
                    FldRef.SetFilter('%1|%2', false, true);
                    FldRef := RecRef.Field(3);
                    FldRef.SetFilter('%1|%2', Row.Kind::B, Row.Kind::C);
                    FldRef := RecRef.Field(4);
                    FldRef.SetFilter('%1|%2', Row.KindC::B, Row.KindC::C);
                    FldRef := RecRef.Field(5);
                    FldRef.SetFilter('%1|%2', Enum::"RF7 Mode"::B, Enum::"RF7 Mode"::C);
                    FldRef := RecRef.Field(6);
                    FldRef.SetFilter('%1|%2', Enum::"RF7 ModeC"::B, Enum::"RF7 ModeC"::C);
                end;
            4:
                begin
                    FldRef := RecRef.Field(2);
                    FldRef.SetFilter('<>%1', false);
                    FldRef := RecRef.Field(3);
                    FldRef.SetFilter('<>%1', Row.Kind::A);
                    FldRef := RecRef.Field(4);
                    FldRef.SetFilter('<>%1', Row.KindC::A);
                    FldRef := RecRef.Field(5);
                    FldRef.SetFilter('<>%1', Enum::"RF7 Mode"::A);
                    FldRef := RecRef.Field(6);
                    FldRef.SetFilter('<>%1', Enum::"RF7 ModeC"::A);
                end;
        end;
    end;
}

report 68869 "RF7 Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RF7 Row")
        {
            RequestFilterFields = Id, Flag, Kind, KindC, Mode, ModeC;

            trigger OnPreDataItem()
            begin
                Cfg.SetBody(Row);
                CurrReport.Break();
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                field(Go; GoValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Cfg.OnValidate(Row);
                    end;
                }
            }
        }

        trigger OnInit()
        begin
            Cfg.OnInit(Row);
        end;

        trigger OnOpenPage()
        begin
            Cfg.OnOpen(Row);
        end;
    }

    trigger OnInitReport()
    begin
        Cfg.OnInitReport(Row);
    end;

    procedure SetIt(Shape: Integer)
    begin
        Cfg.Write(Row, Shape, 0);
        Cfg.Note(Row);
    end;

    var
        Cfg: Codeunit "RF7 Cfg";
        GoValue: Boolean;
}

report 68870 "RF7 Saved Report"
{
    ProcessingOnly = true;
    UsageCategory = None;

    dataset
    {
        dataitem(Row; "RF7 Row")
        {
            RequestFilterFields = Id, Flag, Kind, KindC, Mode, ModeC;

            trigger OnPreDataItem()
            begin
                Cfg.SetBody(Row);
                CurrReport.Break();
            end;
        }
    }

    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                field(Go; GoValue)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Cfg.OnValidate(Row);
                    end;
                }
            }
        }

        trigger OnInit()
        begin
            Cfg.OnInit(Row);
        end;

        trigger OnOpenPage()
        begin
            Cfg.OnOpen(Row);
        end;
    }

    trigger OnInitReport()
    begin
        Cfg.OnInitReport(Row);
    end;

    procedure SetIt(Shape: Integer)
    begin
        Cfg.Write(Row, Shape, 0);
        Cfg.Note(Row);
    end;

    var
        Cfg: Codeunit "RF7 Cfg";
        GoValue: Boolean;
}

codeunit 68872 "RF7 Request Filter Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cfg: Codeunit "RF7 Cfg";
        Seen: Text;
        SetShape: Integer;
        SetCaption: Integer;
        Change: Boolean;

    [RequestPageHandler]
    procedure PageHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        case SetShape of
            1:
                begin
                    Rpt.Row.SetFilter(Flag, Format(true));
                    Rpt.Row.SetFilter(Kind, 'B');
                    Rpt.Row.SetFilter(KindC, 'Cap B');
                    Rpt.Row.SetFilter(Mode, 'B');
                    Rpt.Row.SetFilter(ModeC, 'Cap B');
                end;
            2:
                begin
                    Rpt.Row.SetFilter(Flag, Format(false) + '..' + Format(true));
                    Rpt.Row.SetFilter(Kind, 'A' + '..' + 'B');
                    Rpt.Row.SetFilter(KindC, 'Cap A' + '..' + 'Cap B');
                    Rpt.Row.SetFilter(Mode, 'A' + '..' + 'B');
                    Rpt.Row.SetFilter(ModeC, 'Cap A' + '..' + 'Cap B');
                end;
            3:
                begin
                    Rpt.Row.SetFilter(Flag, Format(false) + '|' + Format(true));
                    Rpt.Row.SetFilter(Kind, 'B' + '|' + 'C');
                    Rpt.Row.SetFilter(KindC, 'Cap B' + '|' + 'Cap C');
                    Rpt.Row.SetFilter(Mode, 'B' + '|' + 'C');
                    Rpt.Row.SetFilter(ModeC, 'Cap B' + '|' + 'Cap C');
                end;
            4:
                begin
                    Rpt.Row.SetFilter(Flag, '<>' + Format(false));
                    Rpt.Row.SetFilter(Kind, '<>' + 'A');
                    Rpt.Row.SetFilter(KindC, '<>' + 'Cap A');
                    Rpt.Row.SetFilter(Mode, '<>' + 'A');
                    Rpt.Row.SetFilter(ModeC, '<>' + 'Cap A');
                end;
        end;
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag)) + '|' + Rpt.Row.GetFilter(Kind) + '|' + Rpt.Row.GetFilter(KindC) + '|' + Rpt.Row.GetFilter(Mode) + '|' + Rpt.Row.GetFilter(ModeC);
        if Change then begin
            Rpt.Go.SetValue(true);
            Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag)) + '|' + Rpt.Row.GetFilter(Kind) + '|' + Rpt.Row.GetFilter(KindC) + '|' + Rpt.Row.GetFilter(Mode) + '|' + Rpt.Row.GetFilter(ModeC);
        end;
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure SavedPageHandler(var Rpt: TestRequestPage "RF7 Saved Report")
    begin
        case SetShape of
            1:
                begin
                    Rpt.Row.SetFilter(Flag, Format(true));
                    Rpt.Row.SetFilter(Kind, 'B');
                    Rpt.Row.SetFilter(KindC, 'Cap B');
                    Rpt.Row.SetFilter(Mode, 'B');
                    Rpt.Row.SetFilter(ModeC, 'Cap B');
                end;
            2:
                begin
                    Rpt.Row.SetFilter(Flag, Format(false) + '..' + Format(true));
                    Rpt.Row.SetFilter(Kind, 'A' + '..' + 'B');
                    Rpt.Row.SetFilter(KindC, 'Cap A' + '..' + 'Cap B');
                    Rpt.Row.SetFilter(Mode, 'A' + '..' + 'B');
                    Rpt.Row.SetFilter(ModeC, 'Cap A' + '..' + 'Cap B');
                end;
            3:
                begin
                    Rpt.Row.SetFilter(Flag, Format(false) + '|' + Format(true));
                    Rpt.Row.SetFilter(Kind, 'B' + '|' + 'C');
                    Rpt.Row.SetFilter(KindC, 'Cap B' + '|' + 'Cap C');
                    Rpt.Row.SetFilter(Mode, 'B' + '|' + 'C');
                    Rpt.Row.SetFilter(ModeC, 'Cap B' + '|' + 'Cap C');
                end;
            4:
                begin
                    Rpt.Row.SetFilter(Flag, '<>' + Format(false));
                    Rpt.Row.SetFilter(Kind, '<>' + 'A');
                    Rpt.Row.SetFilter(KindC, '<>' + 'Cap A');
                    Rpt.Row.SetFilter(Mode, '<>' + 'A');
                    Rpt.Row.SetFilter(ModeC, '<>' + 'Cap A');
                end;
        end;
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag)) + '|' + Rpt.Row.GetFilter(Kind) + '|' + Rpt.Row.GetFilter(KindC) + '|' + Rpt.Row.GetFilter(Mode) + '|' + Rpt.Row.GetFilter(ModeC);
        if Change then begin
            Rpt.Go.SetValue(true);
            Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag)) + '|' + Rpt.Row.GetFilter(Kind) + '|' + Rpt.Row.GetFilter(KindC) + '|' + Rpt.Row.GetFilter(Mode) + '|' + Rpt.Row.GetFilter(ModeC);
        end;
        Rpt.OK().Invoke();
    end;

    local procedure Start()
    begin
        Cfg.Reset();
        Seen := '';
        SetShape := 0;
        Change := false;
    end;

    local procedure ShapeName(Shape: Integer): Text
    begin
        case Shape of
            1:
                exit('one');
            2:
                exit('range');
            3:
                exit('or');
            4:
                exit('not');
        end;
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_Values()
    // CLAIM: what the handler reads for filters OnOpenPage writes with SetRange and SetFilter, and what the data item reads.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 0);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('one body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range body', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or body', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not body', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_Names()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetFilter with member names.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 1);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_Captions()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetFilter with captions.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 2);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_SetViewText()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetView with a WHERE text.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 3);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_SetViewGetView()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetView(GetView()).
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 4);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_SetViewGetViewNames()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetView(GetView(false)).
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 5);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_Copy()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with Copy.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 6);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_CopyFilters()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with CopyFilters.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 7);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_FieldRefSetTable()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with a FieldRef filter handed back with SetTable.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 8);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OpenPage_SetRecFilter()
    // CLAIM: what the handler reads when OnOpenPage writes the filter with SetRecFilter.
    begin
        Start();
        Cfg.Open(1, 9);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('one', Seen);
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure RecordArgument()
    // CLAIM: what the handler reads for a filter on the record argument of Report.RunModal.
    var
        Shape: Integer;
        Row: Record "RF7 Row";
    begin
        for Shape := 1 to 4 do begin
            Start();
            Clear(Row);
            Cfg.Write(Row, Shape, 0);
            Report.RunModal(Report::"RF7 Report", true, false, Row);
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure SetTableView()
    // CLAIM: what the handler reads for a filter handed over with SetTableView.
    var
        Shape: Integer;
        Row: Record "RF7 Row";
        Rpt: Report "RF7 Report";
    begin
        for Shape := 1 to 4 do begin
            Start();
            Clear(Row);
            Clear(Rpt);
            Cfg.Write(Row, Shape, 0);
            Rpt.SetTableView(Row);
            Rpt.RunModal();
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SavedPageHandler')]
    procedure SavedFromHandler()
    // CLAIM: what the next run reads for a filter the handler set and OK stored with SaveValues.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            SetShape := Shape;
            Report.RunModal(Report::"RF7 Saved Report");
            SetShape := 0;
            Report.RunModal(Report::"RF7 Saved Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('one body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range body', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or body', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not body', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SavedPageHandler')]
    procedure SavedFromOpenPage()
    // CLAIM: what the next run reads for a filter OnOpenPage set and OK stored, when that run sets nothing.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 0);
            Report.RunModal(Report::"RF7 Saved Report");
            Cfg.Open(0, 0);
            Report.RunModal(Report::"RF7 Saved Report");
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ParametersFromHandler()
    // CLAIM: what a run reads for the filters of a parameters text, after the handler set them in the run that returned the text.
    var
        Shape: Integer;
        Parameters: Text;
    begin
        for Shape := 1 to 4 do begin
            Start();
            SetShape := Shape;
            Parameters := Report.RunRequestPage(Report::"RF7 Report");
            SetShape := 0;
            Parameters := Report.RunRequestPage(Report::"RF7 Report", Parameters);
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ParametersFromOpenPage()
    // CLAIM: what a run reads for the filters of a parameters text, after OnOpenPage set them in the run that returned the text.
    var
        Shape: Integer;
        Parameters: Text;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Cfg.Open(Shape, 0);
            Parameters := Report.RunRequestPage(Report::"RF7 Report");
            Cfg.Open(0, 0);
            Parameters := Report.RunRequestPage(Report::"RF7 Report", Parameters);
            Observer.Observe(ShapeName(Shape), Seen);
        end;
        Observer.Expect('one', '1|1|1|20|5');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OnInit()
    // CLAIM: whether a filter the request page OnInit trigger writes is on the page and the data item.
    begin
        Start();
        Cfg.Init(1);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('one', Seen);
        Observer.Observe('one body', Cfg.TakeBody());
        Observer.Observe('one write', Cfg.TakeWritten());
        Start();
        Cfg.Init(3);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('or', Seen);
        Observer.Observe('or body', Cfg.TakeBody());
        Observer.Observe('or write', Cfg.TakeWritten());
        Observer.Expect('one', '||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or', '||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OnInitReport()
    // CLAIM: whether a filter OnInitReport writes before RunModal is on the page and the data item.
    begin
        Start();
        Cfg.Rep(1);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('one', Seen);
        Observer.Observe('one body', Cfg.TakeBody());
        Observer.Observe('one write', Cfg.TakeWritten());
        Start();
        Cfg.Rep(3);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('or', Seen);
        Observer.Observe('or body', Cfg.TakeBody());
        Observer.Observe('or write', Cfg.TakeWritten());
        Observer.Expect('one', '||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or', '||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcedureBeforeRunModal()
    // CLAIM: whether a filter a report procedure writes before RunModal is on the page and the data item.
    var
        Rpt: Report "RF7 Report";
    begin
        Start();
        Clear(Rpt);
        Rpt.SetIt(1);
        Rpt.RunModal();
        Observer.Observe('one', Seen);
        Observer.Observe('one body', Cfg.TakeBody());
        Observer.Observe('one write', Cfg.TakeWritten());
        Start();
        Clear(Rpt);
        Rpt.SetIt(3);
        Rpt.RunModal();
        Observer.Observe('or', Seen);
        Observer.Observe('or body', Cfg.TakeBody());
        Observer.Observe('or write', Cfg.TakeWritten());
        Observer.Expect('one', '||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or', '||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure OnInitReportRequestPage()
    // CLAIM: what RunRequestPage reads for a filter OnInitReport writes first.
    var
        Rpt: Report "RF7 Report";
        Parameters: Text;
    begin
        Start();
        Clear(Rpt);
        Cfg.Rep(1);
        Parameters := Rpt.RunRequestPage();
        Observer.Observe('one', Seen);
        Observer.Observe('one write', Cfg.TakeWritten());
        Start();
        Clear(Rpt);
        Cfg.Rep(3);
        Parameters := Rpt.RunRequestPage();
        Observer.Observe('or', Seen);
        Observer.Observe('or write', Cfg.TakeWritten());
        Observer.Expect('one', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure ProcedureRequestPage()
    // CLAIM: what RunRequestPage reads for a filter a report procedure writes first.
    var
        Rpt: Report "RF7 Report";
        Parameters: Text;
    begin
        Start();
        Clear(Rpt);
        Rpt.SetIt(1);
        Parameters := Rpt.RunRequestPage();
        Observer.Observe('one', Seen);
        Observer.Observe('one write', Cfg.TakeWritten());
        Start();
        Clear(Rpt);
        Rpt.SetIt(3);
        Parameters := Rpt.RunRequestPage();
        Observer.Observe('or', Seen);
        Observer.Observe('or write', Cfg.TakeWritten());
        Observer.Expect('one', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_Values_OnEmptyField()
    // CLAIM: whether a write with SetRange and SetFilter after the page is open reaches the page or the data item.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Val(Shape, 0);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '|||| then ||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '|||| then ||||');
        Observer.Expect('range body', '||||');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '|||| then ||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '|||| then ||||');
        Observer.Expect('not body', '||||');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_Values_SameFilter()
    // CLAIM: what the handler reads after SetRange and SetFilter writes the filter the page opened with once more.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Open(Shape, 0);
            Cfg.Val(Shape, 0);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5 then 0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0 then <>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_SetViewText_OnEmptyField()
    // CLAIM: whether a write with SetView after the page is open reaches the page or the data item.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Val(Shape, 3);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '|||| then ||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '|||| then ||||');
        Observer.Expect('range body', '||||');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '|||| then ||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '|||| then ||||');
        Observer.Expect('not body', '||||');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_SetViewText_SameFilter()
    // CLAIM: what the handler reads after SetView writes the filter the page opened with once more.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Open(Shape, 0);
            Cfg.Val(Shape, 3);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5 then 0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0 then <>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_Copy_OnEmptyField()
    // CLAIM: whether a write with Copy after the page is open reaches the page or the data item.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Val(Shape, 6);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '|||| then ||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '|||| then ||||');
        Observer.Expect('range body', '||||');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '|||| then ||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '|||| then ||||');
        Observer.Expect('not body', '||||');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_Copy_SameFilter()
    // CLAIM: what the handler reads after Copy writes the filter the page opened with once more.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Open(Shape, 0);
            Cfg.Val(Shape, 6);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5 then 0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0 then <>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_FieldRefSetTable_OnEmptyField()
    // CLAIM: whether a write with a FieldRef and SetTable after the page is open reaches the page or the data item.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Val(Shape, 8);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '|||| then ||||');
        Observer.Expect('one body', '||||');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '|||| then ||||');
        Observer.Expect('range body', '||||');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '|||| then ||||');
        Observer.Expect('or body', '||||');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '|||| then ||||');
        Observer.Expect('not body', '||||');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_FieldRefSetTable_SameFilter()
    // CLAIM: what the handler reads after a FieldRef and SetTable writes the filter the page opened with once more.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            Change := true;
            Cfg.Open(Shape, 0);
            Cfg.Val(Shape, 8);
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' write', Cfg.TakeWritten());
        end;
        Observer.Expect('one', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '0..1|0..1|0..1|10..20|0..5 then 0..1|0..1|0..1|10..20|0..5');
        Observer.Expect('range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>0|<>0|<>0|<>10|<>0 then <>0|<>0|<>0|<>10|<>0');
        Observer.Expect('not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_SetRecFilter_SameFilter()
    // CLAIM: what the handler reads after SetRecFilter writes the filter the page opened with once more.
    begin
        Start();
        Change := true;
        Cfg.Open(1, 0);
        Cfg.Val(1, 9);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('one', Seen);
        Observer.Observe('one write', Cfg.TakeWritten());
        Observer.Expect('one', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one write', '{true}|B|Cap B|B|Cap B');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure AfterOpen_OtherFilter()
    // CLAIM: whether another filter written after the page is open reaches the page or the data item.
    begin
        Start();
        Change := true;
        Cfg.Open(1, 0);
        Cfg.Val(2, 0);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(2), Seen);
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(2) + ' body', Cfg.TakeBody());
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(2) + ' write', Cfg.TakeWritten());
        Start();
        Change := true;
        Cfg.Open(1, 0);
        Cfg.Val(3, 0);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(3), Seen);
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(3) + ' body', Cfg.TakeBody());
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(3) + ' write', Cfg.TakeWritten());
        Start();
        Change := true;
        Cfg.Open(1, 0);
        Cfg.Val(4, 0);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(4), Seen);
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(4) + ' body', Cfg.TakeBody());
        Observer.Observe(ShapeName(1) + ' then ' + ShapeName(4) + ' write', Cfg.TakeWritten());
        Start();
        Change := true;
        Cfg.Open(3, 0);
        Cfg.Val(1, 0);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(1), Seen);
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(1) + ' body', Cfg.TakeBody());
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(1) + ' write', Cfg.TakeWritten());
        Start();
        Change := true;
        Cfg.Open(3, 0);
        Cfg.Val(4, 0);
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(4), Seen);
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(4) + ' body', Cfg.TakeBody());
        Observer.Observe(ShapeName(3) + ' then ' + ShapeName(4) + ' write', Cfg.TakeWritten());
        Observer.Expect('one then range', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one then range body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('one then range write', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('one then or', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one then or body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('one then or write', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('one then not', '1|1|1|20|5 then 1|1|1|20|5');
        Observer.Expect('one then not body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('one then not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Expect('or then one', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or then one body', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or then one write', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('or then not', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C then {false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or then not body', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or then not write', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure HandlerSetFilter()
    // CLAIM: what the handler reads back for its own SetFilter on an empty field, and what the data item reads.
    var
        Shape: Integer;
    begin
        for Shape := 1 to 4 do begin
            Start();
            SetShape := Shape;
            Report.RunModal(Report::"RF7 Report");
            Observer.Observe(ShapeName(Shape), Seen);
            Observer.Observe(ShapeName(Shape) + ' body', Cfg.TakeBody());
        end;
        Observer.Expect('one', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('one body', '{true}|B|Cap B|B|Cap B');
        Observer.Expect('range', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('range body', '{false}..{true}|A..B|Cap A..Cap B|A..B|Cap A..Cap B');
        Observer.Expect('or', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('or body', '{false}|{true}|B|C|Cap B|Cap C|B|C|Cap B|Cap C');
        Observer.Expect('not', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Expect('not body', '<>{false}|<>A|<>Cap A|<>A|<>Cap A');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BooleanTrueHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.Row.SetFilter(Flag, 'true');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure OptionNameHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(KindC));
        Rpt.Row.SetFilter(KindC, 'B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(KindC));
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure OptionDigitHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, '1');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure BooleanDigitHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.Row.SetFilter(Flag, '1');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure EnumDigitHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.Row.SetFilter(Mode, '1');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.OK().Invoke();
    end;

    [RequestPageHandler]
    procedure EnumOrdinalHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.Row.SetFilter(Mode, '20');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('BooleanTrueHandler')]
    procedure HandlerSetFilter_BooleanTrue()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the literal 'true'.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('boolean true', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('boolean true', ' then ');
        Observer.Expect('body', '||||');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OptionNameHandler')]
    procedure HandlerSetFilter_OptionName()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the literal 'B' on the option field with OptionCaption.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('captioned option name', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('captioned option name', ' then ');
        Observer.Expect('body', '||||');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('OptionDigitHandler')]
    procedure HandlerSetFilter_OptionDigit()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the literal '1' on the option field.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('option 1', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('option 1', ' then B');
        Observer.Expect('body', '|B|||');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('BooleanDigitHandler')]
    procedure HandlerSetFilter_BooleanDigit()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the text of boolean 1.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('boolean 1', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('boolean 1', ' then {true}');
        Observer.Expect('body', '{true}||||');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EnumDigitHandler')]
    procedure HandlerSetFilter_EnumDigit()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the text of enum 1.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('enum 1', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('enum 1', ' then ');
        Observer.Expect('body', '||||');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('EnumOrdinalHandler')]
    procedure HandlerSetFilter_EnumOrdinal()
    // CLAIM: what the handler reads back, and what the data item reads, after SetFilter with the text of enum ordinal 20.
    begin
        Start();
        Report.RunModal(Report::"RF7 Report");
        Observer.Observe('enum ordinal 20', Seen);
        Observer.Observe('body', Cfg.TakeBody());
        Observer.Expect('enum ordinal 20', ' then B');
        Observer.Expect('body', '|||B|');
        Observer.Verify();
    end;

    local procedure Observe1(Label: Text)
    begin
        Observer.Observe(Label, Seen);
        Observer.Observe(Label + ' body', Cfg.TakeOne());
    end;

    [RequestPageHandler]
    procedure OtherOptionHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OtherOptionHandler')]
    procedure HandlerOver_OtherOption()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then 1');
        Observer.Expect('Kind body', 'C');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure SameOptionHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('SameOptionHandler')]
    procedure HandlerOver_SameOption()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then B');
        Observer.Expect('Kind body', 'B');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionNotNarrowerHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, '<>A');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionNotNarrowerHandler')]
    procedure HandlerOver_OptionNotNarrower()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then 1');
        Observer.Expect('Kind body', '<>A');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionOrToNotHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, '<>A');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionOrToNotHandler')]
    procedure HandlerOver_OptionOrToNot()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B|C');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', 'B|C then <>A');
        Observer.Expect('Kind body', '<>A');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionRangeToOrHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'A|B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionRangeToOrHandler')]
    procedure HandlerOver_OptionRangeToOr()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'A..B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '0..1 then A|B');
        Observer.Expect('Kind body', 'A|B');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionToSameRangeHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'B..B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionToSameRangeHandler')]
    procedure HandlerOver_OptionToSameRange()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then B..B');
        Observer.Expect('Kind body', 'B..B');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionToSameOrHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'B|B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionToSameOrHandler')]
    procedure HandlerOver_OptionToSameOr()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then 1');
        Observer.Expect('Kind body', 'B|B');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionClearHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, '');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionClearHandler')]
    procedure HandlerOver_OptionClear()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then ');
        Observer.Expect('Kind body', '');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionTwiceHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'A|B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionTwiceHandler')]
    procedure HandlerOver_OptionTwice()
    // CLAIM: what the handler reads back after it sets Kind over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', '1 then 1 then 1');
        Observer.Expect('Kind body', 'A|B');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OptionNoFilterTwiceHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'B');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.Row.SetFilter(Kind, 'C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Kind));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OptionNoFilterTwiceHandler')]
    procedure HandlerOver_OptionNoFilterTwice()
    // CLAIM: what the handler reads back after it sets Kind twice on a field the page opened without a filter, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(3, '');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Kind');
        Observer.Expect('Kind', ' then B then B');
        Observer.Expect('Kind body', 'C');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CaptionedOptionHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(KindC));
        Rpt.Row.SetFilter(KindC, 'Cap C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(KindC));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CaptionedOptionHandler')]
    procedure HandlerOver_CaptionedOption()
    // CLAIM: what the handler reads back after it sets KindC over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(4, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('KindC');
        Observer.Expect('KindC', '1 then 1');
        Observer.Expect('KindC body', 'Cap C');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OtherBooleanHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.Row.SetFilter(Flag, Format(false));
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OtherBooleanHandler')]
    procedure HandlerOver_OtherBoolean()
    // CLAIM: what the handler reads back after it sets Flag over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(2, Format(true));
        Report.RunModal(Report::"RF7 Report");
        Observe1('Flag');
        Observer.Expect('Flag', '1 then 1');
        Observer.Expect('Flag body', '{false}');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure SameBooleanHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.Row.SetFilter(Flag, Format(true));
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('SameBooleanHandler')]
    procedure HandlerOver_SameBoolean()
    // CLAIM: what the handler reads back after it sets Flag over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(2, Format(true));
        Report.RunModal(Report::"RF7 Report");
        Observe1('Flag');
        Observer.Expect('Flag', '1 then {true}');
        Observer.Expect('Flag body', '{true}');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure BooleanNotFalseHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.Row.SetFilter(Flag, '<>' + Format(false));
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Flag));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('BooleanNotFalseHandler')]
    procedure HandlerOver_BooleanNotFalse()
    // CLAIM: what the handler reads back after it sets Flag over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(2, Format(true));
        Report.RunModal(Report::"RF7 Report");
        Observe1('Flag');
        Observer.Expect('Flag', '1 then <>{false}');
        Observer.Expect('Flag body', '<>{false}');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OtherEnumHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.Row.SetFilter(Mode, 'C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Mode));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OtherEnumHandler')]
    procedure HandlerOver_OtherEnum()
    // CLAIM: what the handler reads back after it sets Mode over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(5, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Mode');
        Observer.Expect('Mode', '20 then 20');
        Observer.Expect('Mode body', 'C');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure CaptionedEnumHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(ModeC));
        Rpt.Row.SetFilter(ModeC, 'Cap C');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(ModeC));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('CaptionedEnumHandler')]
    procedure HandlerOver_CaptionedEnum()
    // CLAIM: what the handler reads back after it sets ModeC over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(6, 'B');
        Report.RunModal(Report::"RF7 Report");
        Observe1('ModeC');
        Observer.Expect('ModeC', '5 then 5');
        Observer.Expect('ModeC body', 'Cap C');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure OtherIntegerHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.Row.SetFilter(Id, '2');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('OtherIntegerHandler')]
    procedure HandlerOver_OtherInteger()
    // CLAIM: what the handler reads back after it sets Id over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(1, '1');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Id');
        Observer.Expect('Id', '1 then 1');
        Observer.Expect('Id body', '2');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure IntegerRangeToOrHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.Row.SetFilter(Id, '1|2');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('IntegerRangeToOrHandler')]
    procedure HandlerOver_IntegerRangeToOr()
    // CLAIM: what the handler reads back after it sets Id over the filter the page opened with, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(1, '1..2');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Id');
        Observer.Expect('Id', '1..2 then 1..2');
        Observer.Expect('Id body', '1|2');
        Observer.Verify();
    end;

    [RequestPageHandler]
    procedure IntegerNoFilterTwiceHandler(var Rpt: TestRequestPage "RF7 Report")
    begin
        Seen := Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.Row.SetFilter(Id, '1');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.Row.SetFilter(Id, '2');
        Seen += ' then ' + Cfg.Words(Rpt.Row.GetFilter(Id));
        Rpt.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('IntegerNoFilterTwiceHandler')]
    procedure HandlerOver_IntegerNoFilterTwice()
    // CLAIM: what the handler reads back after it sets Id twice on a field the page opened without a filter, and what the data item reads.
    begin
        Start();
        Cfg.OpenText(1, '');
        Report.RunModal(Report::"RF7 Report");
        Observe1('Id');
        Observer.Expect('Id', ' then 1 then 1');
        Observer.Expect('Id body', '2');
        Observer.Verify();
    end;
}
