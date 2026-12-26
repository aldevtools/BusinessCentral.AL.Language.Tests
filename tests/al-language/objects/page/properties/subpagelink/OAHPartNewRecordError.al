// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/triggers-auto/page/devenv-onnewrecord-page-trigger
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 70489 - 70493 (OAH E *)
// local object: the linked ListPart's raising OnNewRecord is under test; the SingleInstance log is used by test codeunit 70493 only.
// Probe (al-runner issue 10688): the OnNewRecord of a ListPart linked on a List or Card host raises, at the open and when a host or
//   part step reaches it. The runs without a raise are beside each shape. OAHLinkedPartNewRecord.al has the trigger runs themselves.
// Facts (BC 28.5):
//   - Error('x') and Error('') in the part's OnNewRecord do not fail the host step: Next and Previous return Yes, GetLastErrorText
//     holds the text, and the trigger runs twice with no OnAfterGetCurrRecord for the row whose OnNewRecord raised. When the page
//     goes back to a row, the part runs OnAfterGetCurrRecord for that row. ValidationErrorCount is not 0 in most shapes.
//   - Next past the last row with Error() returns Yes, but the List host is back on the last row (E02, E03, E24).
//   - Error() at the open does not fail the open on a List host with a row (E10) or on a Card host (E23). The exception is a List
//     host without rows: there a local BC 28.5 run with Error() in the trigger did not return (the test codeunit timed out), and
//     Error('') was not run at that shape on its own. No test asserts it.
//   - New() on a List host does not run the part's OnNewRecord. The first read of the part runs it, and the error text is set
//     then (E28; E14).
//   - a read of the part can run its triggers: each log takes those runs as show-ev, apart from the following step.
//   - a failing Get does not fail the step either: three runs, ValidationErrorCount 0, the last error text is the Get text.
//   - New() on the part does not fail for Error or Get.
//   - FieldError fails Next to a stored host row without part rows, and the page stays usable (E09). After New() on the part under
//     RunModal the page closes. TestField at the open closes the page.
//   - rows the trigger inserted before it raised stay.
//   - a part row whose key field is blank is what the part shows on the host's new line.
//   - a failing Get at the open of a List host without rows: what a following First() runs differed between two measurements.
//     E20 asserts neither the runs of the part reads after the open nor that step.
// BC versions: 27, 28, 29

table 70489 "OAH E Hdr"
{
    fields { field(1; "Code"; Code[20]) { } field(2; Name; Text[30]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}
table 70490 "OAH E Line"
{
    fields
    {
        field(1; "Header Code"; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[50]) { }
        field(4; Req; Code[10]) { }
    }
    keys { key(PK; "Header Code", "Line No.") { Clustered = true; } }
}
table 70492 "OAH E Side"
{
    fields { field(1; "Code"; Code[20]) { } }
    keys { key(PK; "Code") { Clustered = true; } }
}
codeunit 70491 "OAH E Log"
{
    SingleInstance = true;

    var
        B: Text;
        Steps: Text;
        Kind: Integer;
        Armed: Boolean;
        Stay: Boolean;

    procedure Add(T: Text)
    begin
        B += T + ' ';
    end;

    procedure Note(Name: Text)
    begin
        Steps += '|' + Name + ':' + Take();
    end;

    procedure Step(Entry: Text)
    begin
        Steps += Entry;
    end;

    procedure All() R: Text
    begin
        R := Steps;
    end;

    procedure Dump() R: Text
    begin
        R := 'DUMP ' + Steps + ' ~pending=' + Take();
    end;

    procedure Take() R: Text
    begin
        R := DelChr(B, '>', ' ');
        B := '';
    end;

    procedure Reset(NewKind: Integer; NewStay: Boolean)
    begin
        Kind := NewKind;
        Stay := NewStay;
        Armed := false;
        Steps := '';
        B := '';
    end;

    procedure Arm()
    begin
        Armed := true;
    end;

    procedure Fire(var Line: Record "OAH E Line")
    var
        Side: Record "OAH E Side";
        Hdr: Record "OAH E Hdr";
        n: Integer;
    begin
        if not Armed then
            exit;
        if Stay then begin
            n := Side.Count() + 1;
            Side."Code" := 'T' + Format(n);
            Side.Insert();
            Line.Descr := 'set';
        end;
        case Kind of
            1:
                Error('boom');
            2:
                Error('');
            3:
                Line.FieldError(Req);
            4:
                Line.TestField(Req);
            5:
                Hdr.Get('NOPE');
        end;
    end;
}
page 70489 "OAH E Part"
{
    PageType = ListPart;
    SourceTable = "OAH E Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Descr; Rec.Descr) { ApplicationArea = All; }
                field(HC; Rec."Header Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N(' + Rec."Header Code" + ')');
        Log.Fire(Rec);
        Log.Add('n');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('g(' + Rec."Header Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('c(' + Rec."Header Code" + ')');
    end;

    var
        Log: Codeunit "OAH E Log";
}
page 70490 "OAH E List"
{
    PageType = List;
    SourceTable = "OAH E Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "OAH E Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc(' + Rec."Code" + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN(' + Rec."Code" + ')');
    end;

    var
        Log: Codeunit "OAH E Log";
}
page 70491 "OAH E Card"
{
    PageType = Card;
    SourceTable = "OAH E Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "OAH E Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hg(' + Rec."Code" + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hc(' + Rec."Code" + ')');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('hN(' + Rec."Code" + ')');
    end;

    var
        Log: Codeunit "OAH E Log";
}

codeunit 70493 "OAH E Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "OAH E Log";
        Pre: Text;
        Armed: Text;
        Direct: Boolean;
        Stay: Boolean;
        SkipSecondStep: Boolean;

    local procedure Seed(Hosts: Integer; L1: Integer; L2: Integer)
    var
        Hdr: Record "OAH E Hdr";
        Line: Record "OAH E Line";
        Side: Record "OAH E Side";
    begin
        Hdr.DeleteAll();
        Line.DeleteAll();
        Side.DeleteAll();
        if Hosts >= 1 then begin
            Hdr."Code" := 'H1';
            Hdr.Insert();
        end;
        if Hosts >= 2 then begin
            Hdr."Code" := 'H2';
            Hdr.Insert();
        end;
        if L1 > 0 then
            AddLine('H1');
        if L2 > 0 then
            AddLine('H2');
        Commit();
    end;

    local procedure AddLine(C: Code[20])
    var
        Line: Record "OAH E Line";
    begin
        Line."Header Code" := C;
        Line."Line No." := 10000;
        Line.Descr := 'row ' + C;
        Line.Insert();
    end;

    local procedure Note(Name: Text)
    begin
        Log.Note(Name);
    end;

    local procedure Rows() R: Text
    var
        Hdr: Record "OAH E Hdr";
        Line: Record "OAH E Line";
        Side: Record "OAH E Side";
    begin
        R := 'h=';
        if Hdr.FindSet() then
            repeat
                R += '[' + Hdr."Code" + ']';
            until Hdr.Next() = 0;
        R += ' l=';
        if Line.FindSet() then
            repeat
                R += '[' + Line."Header Code" + ',' + Format(Line."Line No.") + ',' + Line.Descr + ']';
            until Line.Next() = 0;
        R += ' side=' + Format(Side.Count());
    end;

    local procedure Act(var P: TestPage "OAH E List"; What: Text) R: Text
    begin
        case What of
            'first':
                R := Format(P.First());
            'next':
                R := Format(P.Next());
            'prev':
                R := Format(P.Previous());
            'hnew':
                P.New();
            'pnew':
                P.Lines.New();
            'pfirst':
                R := Format(P.Lines.First());
        end;
    end;

    [TryFunction]
    local procedure TryAct(var P: TestPage "OAH E List"; What: Text; var R: Text)
    begin
        R := Act(P, What);
    end;

    local procedure Step(var P: TestPage "OAH E List"; What: Text; Name: Text)
    var
        R: Text;
        V: Text;
    begin
        ClearLastError();
        if Direct then begin
            R := Act(P, What);
            V := 'ok ' + R;
        end else
            if TryAct(P, What, R) then
                V := 'ok ' + R
            else
                V := 'RAISED';
        V += ' last=<' + GetLastErrorText() + '>';
        Note(Name + '=' + V);
        ClearLastError();
    end;

    local procedure Show(var P: TestPage "OAH E List"; Name: Text)
    begin
        Log.Step('|' + Name + ': vc=' + Format(P.ValidationErrorCount()) + '/' + Format(P.Lines.ValidationErrorCount()) +
            ' host=' + P."Code".Value() + ' part=' + P.Lines.HC.Value() + '/' + P.Lines.Descr.Value());
        // Reading the part runs its triggers: those runs belong to this read, not to the next step.
        Note(Name + '-ev');
    end;

    local procedure Body(var P: TestPage "OAH E List")
    var
        Parts: List of [Text];
        S: Text;
    begin
        Note('open');
        if Pre <> '' then begin
            Parts := Pre.Split(';');
            foreach S in Parts do begin
                Act(P, S);
                Note(S);
            end;
        end;
        if Armed <> 'open' then begin
            Log.Arm();
            Step(P, Armed, Armed);
        end;
        Show(P, 'show');
        if Stay then begin
            Log.Step('|db:' + Rows());
            P.Lines.Descr.SetValue('typed');
            Note('type');
            Show(P, 'show2');
        end else begin
            Step(P, 'first', '2nd');
            Show(P, 'show2');
        end;
    end;

    [TryFunction]
    local procedure TryOpen(var P: TestPage "OAH E List")
    begin
        P.OpenEdit();
    end;

    local procedure RunLE(Hosts: Integer; L1: Integer; L2: Integer; NewPre: Text; NewArmed: Text; Kind: Integer; NewDirect: Boolean; NewStay: Boolean)
    var
        P: TestPage "OAH E List";
        R: Text;
    begin
        Pre := NewPre;
        Armed := NewArmed;
        Direct := NewDirect;
        Stay := NewStay;
        Seed(Hosts, L1, L2);
        Log.Reset(Kind, NewStay);
        ClearLastError();
        if Armed = 'open' then
            Log.Arm();
        if Direct or (Armed <> 'open') then
            P.OpenEdit()
        else
            if not TryOpen(P) then
                Error('OPEN RAISED last=<%1> %2', GetLastErrorText(), Log.Take());
        if Armed = 'open' then
            Log.Step('|openlast=<' + GetLastErrorText() + '>');
        Body(P);
        P.Close();
        Note('close');
        R := Log.All() + '|rows:' + Rows();
        // E20: what the part reads after the open and First() run is not asserted (see the header).
        if SkipSecondStep then
            R := CopyStr(R, 1, StrPos(R, '|show-ev:') - 1) + CopyStr(R, StrPos(R, '|rows:'));
        Observer.Observe('result', R);
    end;

    [ModalPageHandler]
    procedure Handler(var P: TestPage "OAH E List")
    begin
        if Armed = 'open' then
            Log.Step('|openlast=<' + GetLastErrorText() + '>');
        Body(P);
    end;

    [TryFunction]
    local procedure TryModal()
    var
        Hdr: Record "OAH E Hdr";
    begin
        Page.RunModal(Page::"OAH E List", Hdr);
    end;

    local procedure RunLM(Hosts: Integer; L1: Integer; L2: Integer; NewPre: Text; NewArmed: Text; Kind: Integer)
    begin
        Pre := NewPre;
        Armed := NewArmed;
        Direct := false;
        Stay := false;
        Seed(Hosts, L1, L2);
        Log.Reset(Kind, false);
        ClearLastError();
        if Armed = 'open' then
            Log.Arm();
        if not TryModal() then begin
            Observer.Observe('result', 'MODAL RAISED last=<' + GetLastErrorText() + '> ' + Log.Dump());
            exit;
        end;
        Note('close');
        Observer.Observe('result', Log.All() + '|rows:' + Rows());
    end;

    local procedure ActCard(var P: TestPage "OAH E Card"; What: Text) R: Text
    begin
        case What of
            'first':
                R := Format(P.First());
            'next':
                R := Format(P.Next());
            'pnew':
                P.Lines.New();
        end;
    end;

    [TryFunction]
    local procedure TryActCard(var P: TestPage "OAH E Card"; What: Text; var R: Text)
    begin
        R := ActCard(P, What);
    end;

    local procedure StepCard(var P: TestPage "OAH E Card"; What: Text; Name: Text)
    var
        R: Text;
        V: Text;
    begin
        ClearLastError();
        if TryActCard(P, What, R) then
            V := 'ok ' + R
        else
            V := 'RAISED';
        V += ' last=<' + GetLastErrorText() + '>';
        Note(Name + '=' + V);
        ClearLastError();
    end;

    local procedure ShowCard(var P: TestPage "OAH E Card"; Name: Text)
    begin
        Log.Step('|' + Name + ': vc=' + Format(P.ValidationErrorCount()) + '/' + Format(P.Lines.ValidationErrorCount()) +
            ' host=' + P."Code".Value() + ' part=' + P.Lines.HC.Value() + '/' + P.Lines.Descr.Value());
        Note(Name + '-ev');
    end;

    local procedure BodyCard(var P: TestPage "OAH E Card")
    var
        Parts: List of [Text];
        S: Text;
    begin
        Note('open');
        if Pre <> '' then begin
            Parts := Pre.Split(';');
            foreach S in Parts do begin
                ActCard(P, S);
                Note(S);
            end;
        end;
        if Armed <> 'open' then begin
            Log.Arm();
            StepCard(P, Armed, Armed);
        end;
        ShowCard(P, 'show');
        StepCard(P, 'first', '2nd');
        ShowCard(P, 'show2');
    end;

    [TryFunction]
    local procedure TryOpenCard(var P: TestPage "OAH E Card")
    begin
        P.OpenEdit();
    end;

    local procedure RunCE(Hosts: Integer; L1: Integer; L2: Integer; NewPre: Text; NewArmed: Text; Kind: Integer)
    var
        P: TestPage "OAH E Card";
        R: Text;
    begin
        Pre := NewPre;
        Armed := NewArmed;
        Seed(Hosts, L1, L2);
        Log.Reset(Kind, false);
        ClearLastError();
        if Armed = 'open' then
            Log.Arm();
        if Armed <> 'open' then
            P.OpenEdit()
        else
            if not TryOpenCard(P) then
                Error('OPEN RAISED last=<%1> %2', GetLastErrorText(), Log.Take());
        if Armed = 'open' then
            Log.Step('|openlast=<' + GetLastErrorText() + '>');
        BodyCard(P);
        P.Close();
        Note('close');
        R := Log.All() + '|rows:' + Rows();
        Observer.Observe('result', R);
    end;

    [Test]
    procedure E01_ListEdit_NextPastLast_NoRaise()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'next', 0, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<>:hN() hc() N() n c() N() n c() N() n c()|show: vc=0/0 host= part=/|show-ev:N() n c() N() n c() N() n c()|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[][H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E02_ListEdit_NextPastLast_Error()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'next', 1, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<boom>:hN() hc() N() hg(H1) hg(H1) hc(H1) N() g(H1) g(H1) c(H1)|show: vc=0/0 host=H1 part=H1/row H1|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E03_ListEdit_NextPastLast_EmptyError()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'next', 2, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<>:hN() hc() N() hg(H1) hg(H1) hc(H1) N() g(H1) g(H1) c(H1)|show: vc=0/0 host=H1 part=H1/row H1|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E04_ListEdit_NextPastLast_FailingGet()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'next', 5, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<The OAH E Hdr does not exist. Identification fields and values: Code=''NOPE''>:hN() hc() N() N() N()|show: vc=0/0 host= part=/|show-ev:N() N() N() N()|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[][H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E05_ListEdit_NextPastLast_ErrorAfterWrite()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'next', 1, true, true);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<boom>:hN() hc() N() hg(H1) hg(H1) hc(H1) N() g(H1) g(H1) c(H1)|show: vc=0/0 host=H1 part=H1/row H1|show-ev:|db:h=[H1] l=[H1,10000,row H1] side=2|type:|show2: vc=0/0 host=H1 part=H1/typed|show2-ev:|close:|rows:h=[H1] l=[H1,10000,typed] side=2');
        Observer.Verify();
    end;

    [Test]
    procedure E06_ListEdit_NextToEmptyRow_NoRaise()
    begin
        SkipSecondStep := false;
        RunLE(2, 1, 0, 'first', 'next', 0, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H2) hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<>:hg(H2) hg(H2) hc(H2) N(H2) n c(H2) N(H2) n c(H2) N(H2) n c(H2)|show: vc=0/0 host=H2 part=H2/|show-ev:|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1][H2] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E07_ListEdit_NextToEmptyRow_Error()
    begin
        SkipSecondStep := false;
        RunLE(2, 1, 0, 'first', 'next', 1, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H2) hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<boom>:hg(H2) hg(H2) hc(H2) N(H2) N(H2)|show: vc=2/2 host=H2 part=/|show-ev:|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1][H2] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E08_ListEdit_NextToEmptyRow_FailingGet()
    begin
        SkipSecondStep := false;
        RunLE(2, 1, 0, 'first', 'next', 5, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H2) hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<The OAH E Hdr does not exist. Identification fields and values: Code=''NOPE''>:hg(H2) hg(H2) hc(H2) N(H2) N(H2) N(H2)|show: vc=0/0 host=H2 part=/|show-ev:N(H2)|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1][H2] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E09_ListEdit_NextToEmptyRow_FieldError()
    begin
        SkipSecondStep := false;
        RunLE(2, 1, 0, 'first', 'next', 3, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H2) hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=RAISED last=<You must specify Req in OAH E Line Header Code=''H2'',Line No.=''0''.>:hg(H2) hg(H2) hc(H2) N(H2)|show: vc=0/0 host=H2 part=/|show-ev:|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1][H2] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E10_ListEdit_OpenEmptyPart_Error()
    begin
        SkipSecondStep := false;
        RunLE(1, 0, 0, '', 'open', 1, false, false);
        Observer.Expect('result', '|openlast=<boom>|open:hg(H1) hg(H1) hc(H1) N(H1) N(H1)|show: vc=2/2 host=H1 part=/|show-ev:|2nd=ok Yes last=<>:|show2: vc=2/2 host=H1 part=/|show2-ev:|close:|rows:h=[H1] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E11_ListEdit_OpenEmptyPart_FailingGet()
    begin
        SkipSecondStep := false;
        RunLE(1, 0, 0, '', 'open', 5, false, false);
        Observer.Expect('result', '|openlast=<The OAH E Hdr does not exist. Identification fields and values: Code=''NOPE''>|open:hg(H1) hg(H1) hc(H1) N(H1) N(H1) N(H1)|show: vc=0/0 host=H1 part=/|show-ev:N(H1)|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=/|show2-ev:|close:|rows:h=[H1] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E12_ListEdit_PreviousBack_NoRaise()
    begin
        SkipSecondStep := false;
        RunLE(1, 0, 0, 'first;next', 'prev', 0, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) N(H1) n c(H1) N(H1) n c(H1) N(H1) n c(H1)|first:|next:hN() hc() N() n c() N() n c() N() n c()|prev=ok Yes last=<>:hg(H1) hg(H1) hc(H1) N(H1) n c(H1) N(H1) n c(H1) N(H1) n c(H1)|show: vc=0/0 host=H1 part=H1/|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=H1/|show2-ev:|close:|rows:h=[H1] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E13_ListEdit_PreviousBack_Error()
    begin
        SkipSecondStep := false;
        RunLE(1, 0, 0, 'first;next', 'prev', 1, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) N(H1) n c(H1) N(H1) n c(H1) N(H1) n c(H1)|first:|next:hN() hc() N() n c() N() n c() N() n c()|prev=ok Yes last=<boom>:hg(H1) hg(H1) hc(H1) N(H1) N(H1)|show: vc=2/2 host=H1 part=/|show-ev:|2nd=ok Yes last=<>:|show2: vc=2/2 host=H1 part=/|show2-ev:|close:|rows:h=[H1] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E14_ListEdit_HostNew_Error()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'hnew', 1, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|hnew=ok  last=<>:hN() hc()|show: vc=0/2 host= part=/|show-ev:N() N()|2nd=ok Yes last=<>:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[][H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E15_ListEdit_PartNew_NoRaise()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'pnew', 0, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|pnew=ok  last=<>:N(H1) n c(H1)|show: vc=0/0 host=H1 part=H1/|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=H1/|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E16_ListEdit_PartNew_Error()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'pnew', 1, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|pnew=ok  last=<boom>:N(H1) g(H1) g(H1) c(H1)|show: vc=1/1 host=H1 part=H1/row H1|show-ev:|2nd=ok Yes last=<>:|show2: vc=1/1 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E17_ListEdit_PartNew_FailingGet()
    begin
        SkipSecondStep := false;
        RunLE(1, 1, 0, 'first', 'pnew', 5, false, false);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|pnew=ok  last=<The OAH E Hdr does not exist. Identification fields and values: Code=''NOPE''>:N(H1)|show: vc=0/0 host=H1 part=/|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=/|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E18_ListEdit_PartFirstNoHost_NoRaise()
    begin
        SkipSecondStep := false;
        RunLE(0, 0, 0, '', 'pfirst', 0, false, false);
        Observer.Expect('result', '|open:hN() hc() hN() hc() N() n c() N() n c() N() n c()|pfirst=ok No last=<>:N() n c() N() n c() N() n c()|show: vc=0/0 host= part=/|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host= part=/|show2-ev:|close:|rows:h=[] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E19_ListEdit_PartFirstNoHost_Error()
    begin
        SkipSecondStep := false;
        RunLE(0, 0, 0, '', 'pfirst', 1, false, false);
        Observer.Expect('result', '|open:hN() hc() hN() hc() N() n c() N() n c() N() n c()|pfirst=ok No last=<boom>:N() N()|show: vc=2/2 host= part=/|show-ev:|2nd=ok Yes last=<>:|show2: vc=2/2 host= part=/|show2-ev:|close:|rows:h=[] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E20_ListEdit_OpenNoHost_FailingGet()
    begin
        SkipSecondStep := true;
        RunLE(0, 0, 0, '', 'open', 5, false, false);
        Observer.Expect('result', '|openlast=<The OAH E Hdr does not exist. Identification fields and values: Code=''NOPE''>|open:hN() hc() hN() hc() N() N() N()|show: vc=0/0 host= part=/|rows:h=[] l= side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E21_CardEdit_NextToEmptyRow_Error()
    begin
        SkipSecondStep := false;
        RunCE(2, 1, 0, 'first', 'next', 1);
        Observer.Expect('result', '|open:hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:hg(H1) hc(H1)|next=ok Yes last=<boom>:hg(H2) hc(H2) N(H2) N(H2)|show: vc=2/2 host=H2 part=/|show-ev:|2nd=ok Yes last=<>:hg(H1) hc(H1) g(H1) g(H1) c(H1)|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1][H2] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E22_CardEdit_PartNew_Error()
    begin
        SkipSecondStep := false;
        RunCE(1, 1, 0, 'first', 'pnew', 1);
        Observer.Expect('result', '|open:hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:hg(H1) hc(H1)|pnew=ok  last=<boom>:N(H1) g(H1) g(H1) c(H1)|show: vc=1/1 host=H1 part=H1/row H1|show-ev:|2nd=ok Yes last=<>:hg(H1) hc(H1)|show2: vc=1/1 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    procedure E23_CardEdit_OpenNoHost_Error()
    begin
        SkipSecondStep := false;
        RunCE(0, 0, 0, '', 'open', 1);
        Observer.Expect('result', '|openlast=<boom>|open:hN() hc() N() N()|show: vc=2/2 host= part=/|show-ev:|2nd=ok No last=<>:hN() hc()|show2: vc=2/2 host= part=/|show2-ev:|close:|rows:h= l= side=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure E24_ListModal_NextPastLast_Error()
    begin
        SkipSecondStep := false;
        RunLM(1, 1, 0, 'first', 'next', 1);
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|next=ok Yes last=<boom>:hN() hc() N() hg(H1) hg(H1) hc(H1) N() g(H1) g(H1) c(H1)|show: vc=0/0 host=H1 part=H1/row H1|show-ev:|2nd=ok Yes last=<>:|show2: vc=0/0 host=H1 part=H1/row H1|show2-ev:|close:|rows:h=[H1] l=[H1,10000,row H1] side=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure E25_ListModal_OpenEmptyPart_TestField()
    begin
        SkipSecondStep := false;
        RunLM(1, 0, 0, '', 'open', 4);
        Observer.Expect('result', 'MODAL RAISED last=<Req must have a value in OAH E Line: Header Code=H1, Line No.=0. It cannot be zero or empty.> DUMP  ~pending=hg(H1) hg(H1) hc(H1) N(H1)');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('Handler')]
    procedure E26_ListModal_PartNew_FieldError()
    begin
        SkipSecondStep := false;
        RunLM(1, 1, 0, 'first', 'pnew', 3);
        Observer.Expect('result', 'MODAL RAISED last=<You must specify Req in OAH E Line Header Code=''H1'',Line No.=''0''.> DUMP |open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first: ~pending=N(H1)');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure OrphanHandler(var P: TestPage "OAH E List")
    var
        R: Boolean;
    begin
        Observer.Observe('open log', Log.Take());
        R := P.First();
        Observer.Observe('first', Format(R) + ' ' + P."Code".Value());
        Observer.Observe('first log', Log.Take());
        R := P.Next();
        Observer.Observe('next', Format(R) + ' ' + P."Code".Value());
        Observer.Observe('next log', Log.Take());
        R := P.Lines.First();
        Observer.Observe('partfirst', Format(R) + ' ' + P.Lines.Descr.Value());
        Observer.Observe('partfirst log', Log.Take());
        R := P.Previous();
        Observer.Observe('prev', Format(R) + ' ' + P."Code".Value());
        Observer.Observe('prev log', Log.Take());
    end;

    [Test]
    [HandlerFunctions('OrphanHandler')]
    procedure E27_ListModal_NextPastLast_OrphanPartRow()
    var
        Hdr: Record "OAH E Hdr";
        Line: Record "OAH E Line";
    begin
        Seed(1, 1, 0);
        Line."Line No." := 10000;
        Line.Insert();
        Commit();
        Log.Reset(0, false);
        Page.RunModal(Page::"OAH E List", Hdr);
        Observer.Expect('open log', 'hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)');
        Observer.Expect('first', 'Yes H1');
        Observer.Expect('first log', '');
        Observer.Expect('next', 'Yes ');
        Observer.Expect('next log', 'hN() hc() g() g() c()');
        Observer.Expect('partfirst', 'Yes ');
        Observer.Expect('partfirst log', 'g() g() c()');
        Observer.Expect('prev', 'Yes H1');
        Observer.Expect('prev log', 'hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)');
        Observer.Verify();
    end;

    [Test]
    procedure E28_ListEdit_HostNew_Error_ThenPartRead()
    var
        P: TestPage "OAH E List";
        Part: Text;
    begin
        Seed(1, 1, 0);
        Log.Reset(1, false);
        Direct := false;
        ClearLastError();
        P.OpenEdit();
        Note('open');
        P.First();
        Note('first');
        Log.Arm();
        Step(P, 'hnew', 'hnew');
        Part := P.Lines.HC.Value();
        Note('read=' + Part + ' last=<' + GetLastErrorText() + '>');
        P.Close();
        Note('close');
        Observer.Observe('result', Log.All());
        Observer.Expect('result', '|open:hg(H1) hg(H1) hc(H1) g(H1) g(H1) c(H1)|first:|hnew=ok  last=<>:hN() hc()|read= last=<boom>:N() N()|close:');
        Observer.Verify();
    end;
}
