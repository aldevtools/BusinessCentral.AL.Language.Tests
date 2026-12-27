// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 70481 - 70488 (OAH *)
// local object: the linked ListPart and its triggers are under test; the SingleInstance log is used by test codeunit 70488 only.
// Probe (al-runner issue 10688): a ListPart linked on a List host that is opened with Page.RunModal (with a blank record, with a record
//   positioned on a row, and with no host rows) or OpenEdit, the host's Next onto its new line and back, and the new line of a part after New()
//   and on a new host row with a blank key. OnNewRecord that raises an error is in OAHPartNewRecordError.al.
// Facts (BC 27.5, 28.5 and 29.0):
//   - while the host row has a part row, the part runs no OnNewRecord, also when RunModal gets a record positioned on a host row.
//   - after the host moves to a row without part rows, OnNewRecord runs and Rec holds that row's code in the key field of the link.
//   - New() on the part runs OnNewRecord with the values of the key fields of the link; non-key link fields stay blank, and stay blank in the stored line.
//   - on a new host row with a blank key (OpenNew, New() on a List host) the key field of the link is blank in OnNewRecord. After New() on the
//     part that row is stored (Get succeeds; M04, M05). These cells do not read the host row between New() on the host and New() on the part.
//   - a List host without rows, and Next past the last row, run the part's OnNewRecord while no host row is stored (Get fails). First on the
//     empty part runs it again, and the blank host row is then stored.
//   - the logs keep every run of a trigger: the number of runs is what BC does.
// BC versions: 27, 28, 29

codeunit 70481 "OAH Log"
{
    SingleInstance = true;

    var
        Buf: Text;

    procedure Add(Entry: Text)
    begin
        if Buf <> '' then
            Buf += ';';
        Buf += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Buf;
        Buf := '';
    end;
}

table 70482 "OAH Hdr"
{
    fields
    {
        field(1; "Code"; Code[20]) { }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

table 70483 "OAH Line"
{
    fields
    {
        field(1; "Header Code"; Code[20]) { }
        field(2; Kind; Integer) { }
        field(3; Tag; Code[10]) { }
        field(4; "Line No."; Integer) { }
        field(5; NKF; Code[20]) { }
        field(6; NKC; Code[10]) { }
        field(7; NKFl; Code[10]) { }
        field(8; Descr; Text[50]) { }
    }
    keys
    {
        key(PK; "Header Code", Kind, Tag, "Line No.") { Clustered = true; }
    }
}

page 70484 "OAH Part"
{
    PageType = ListPart;
    SourceTable = "OAH Line";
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
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Hdr: Record "OAH Hdr";
    begin
        Log.Add('NEW(below=' + Format(BelowxRec) + ',hostget=' + Format(Hdr.Get(Rec."Header Code")) + ',' + State() + ')');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('AGR(' + Rec."Header Code" + '/' + Format(Rec."Line No.") + ')');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('AGCR(' + Rec."Header Code" + '/' + Format(Rec."Line No.") + ')');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('INS(' + State() + ')');
        exit(true);
    end;

    local procedure State() Result: Text
    begin
        Result := 'hc=' + Rec."Header Code" + '|k=' + Format(Rec.Kind) + '|t=' + Rec.Tag + '|ln=' + Format(Rec."Line No.") +
            '|nkf=' + Rec.NKF + '|nkc=' + Rec.NKC + '|nkfl=' + Rec.NKFl + '|d=' + Rec.Descr + '|f0=' + Rec.GetFilters();
        Rec.FilterGroup(4);
        Result += '|f4=' + Rec.GetFilters();
        Rec.FilterGroup(0);
    end;

    var
        Log: Codeunit "OAH Log";
}

page 70485 "OAH Hosts Plain"
{
    PageType = List;
    SourceTable = "OAH Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "OAH Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code");
            }
        }
    }
}

page 70486 "OAH Hosts Rich"
{
    PageType = List;
    SourceTable = "OAH Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Headers)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
            }
            part(Lines; "OAH Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code"), Kind = const(1), Tag = filter('T1'), NKF = field("Code"), NKC = const('C'), NKFl = filter('F');
            }
        }
    }
}

page 70487 "OAH Card"
{
    PageType = Card;
    SourceTable = "OAH Hdr";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
            field(Name; Rec.Name) { ApplicationArea = All; }
            part(Lines; "OAH Part")
            {
                ApplicationArea = All;
                SubPageLink = "Header Code" = field("Code"), Kind = const(1), Tag = filter('T1'), NKF = field("Code"), NKC = const('C'), NKFl = filter('F');
            }
        }
    }
}

codeunit 70488 "OAH Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Log: Codeunit "OAH Log";

    local procedure Seed(Hosts: Integer; LinesH1: Integer; LinesH2: Integer)
    var
        Hdr: Record "OAH Hdr";
        Line: Record "OAH Line";
    begin
        Hdr.DeleteAll();
        Line.DeleteAll();
        if Hosts >= 1 then
            AddHdr('H1');
        if Hosts >= 2 then
            AddHdr('H2');
        if LinesH1 > 0 then
            AddLine('H1');
        if LinesH2 > 0 then
            AddLine('H2');
        Commit();
        Log.Take();
    end;

    local procedure AddHdr(HdrCode: Code[20])
    var
        Hdr: Record "OAH Hdr";
    begin
        Hdr.Code := HdrCode;
        Hdr.Insert();
    end;

    local procedure AddLine(HdrCode: Code[20])
    var
        Line: Record "OAH Line";
    begin
        Line."Header Code" := HdrCode;
        Line.Kind := 1;
        Line.Tag := 'T1';
        Line."Line No." := 10000;
        Line.NKF := HdrCode;
        Line.NKC := 'C';
        Line.NKFl := 'F';
        Line.Descr := 'row ' + HdrCode;
        Line.Insert();
    end;

    local procedure Rows() Result: Text
    var
        Line: Record "OAH Line";
        Hdr: Record "OAH Hdr";
    begin
        Result := 'hdrs:';
        if Hdr.FindSet() then
            repeat
                Result += '[' + Hdr.Code + ']';
            until Hdr.Next() = 0;
        Result += ' lines:';
        if Line.FindSet() then
            repeat
                Result += '[' + Line."Header Code" + ',' + Format(Line.Kind) + ',' + Line.Tag + ',' + Format(Line."Line No.") + ',' + Line.NKF + ',' + Line.NKC + ',' + Line.NKFl + ',' + Line.Descr + ']';
            until Line.Next() = 0;
    end;

    local procedure Step(Name: Text)
    begin
        Observer.Observe(Name, Log.Take());
    end;

    local procedure Walk(var P: TestPage "OAH Hosts Plain")
    begin
        Step('open');
        Observer.Observe('first', Format(P.First()));
        Step('after first');
        Observer.Observe('next', Format(P.Next()));
        Step('after next');
        Observer.Observe('part first', Format(P.Lines.First()));
        Observer.Observe('part hc', P.Lines.HC.Value());
        Step('after part first');
    end;

    [ModalPageHandler]
    procedure PlainModal(var P: TestPage "OAH Hosts Plain")
    begin
        Walk(P);
    end;

    local procedure RunPlain()
    var
        Hdr: Record "OAH Hdr";
    begin
        asserterror
        begin
            Page.RunModal(Page::"OAH Hosts Plain", Hdr);
            Error('done');
        end;
        Observer.ObserveError('end');
        Step('close');
    end;

    [Test]
    [HandlerFunctions('PlainModal')]
    procedure M01_Modal_LinesBoth()
    begin
        Seed(2, 1, 1);
        RunPlain();
        Observer.Expect('open', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('after next', 'AGR(H2/10000);AGR(H2/10000);AGCR(H2/10000)');
        Observer.Expect('part first', 'Yes');
        Observer.Expect('part hc', 'H2');
        Observer.Expect('after part first', '');
        Observer.Expect('end|text', 'done');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainModal')]
    procedure M02_Modal_LinesFirstOnly()
    begin
        Seed(2, 1, 0);
        RunPlain();
        Observer.Expect('open', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('after next', 'NEW(below=Yes,hostget=Yes,hc=H2|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H2);AGCR(H2/0);NEW(below=Yes,hostget=Yes,hc=H2|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H2);AGCR(H2/0);NEW(below=Yes,hostget=Yes,hc=H2|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H2);AGCR(H2/0)');
        Observer.Expect('part first', 'No');
        Observer.Expect('part hc', 'H2');
        Observer.Expect('after part first', '');
        Observer.Expect('end|text', 'done');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    local procedure NewLine(Lines: Integer)
    var
        P: TestPage "OAH Hosts Rich";
    begin
        Seed(1, Lines, 0);
        P.OpenEdit();
        P.First();
        Step('open');
        P.Lines.New();
        Step('after new');
        P.Lines.Descr.SetValue('typed');
        Step('after type');
        Observer.Observe('line', P.Lines.HC.Value() + '/' + P.Lines.LineNo.Value());
        P.Close();
        Step('close');
        Observer.Observe('rows', Rows());
    end;

    [Test]
    procedure M03_Rich_WithLines_New()
    begin
        NewLine(1);
        Observer.Expect('open', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('after new', 'NEW(below=Yes,hostget=Yes,hc=H1|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H1, Kind: 1, Tag: T1, NKF: H1, NKC: C, NKFl: F);AGCR(H1/0)');
        Observer.Expect('after type', '');
        Observer.Expect('line', 'H1/0');
        Observer.Expect('close', 'INS(hc=H1|k=1|t=T1|ln=20000|nkf=|nkc=|nkfl=|d=typed|f0=|f4=Header Code: H1, Kind: 1, Tag: T1, NKF: H1, NKC: C, NKFl: F)');
        Observer.Expect('rows', 'hdrs:[H1] lines:[H1,1,T1,10000,H1,C,F,row H1][H1,1,T1,20000,,,,typed]');
        Observer.Verify();
    end;

    [Test]
    procedure M04_Card_NewHostBlankKey()
    var
        P: TestPage "OAH Card";
    begin
        Seed(0, 0, 0);
        P.OpenNew();
        Step('open');
        P.Lines.New();
        Step('after new');
        P.Lines.Descr.SetValue('typed');
        Step('after type');
        P.Close();
        Step('close');
        Observer.Observe('rows', Rows());
        Observer.Expect('open', 'NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0)');
        Observer.Expect('after new', 'NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0)');
        Observer.Expect('after type', '');
        Observer.Expect('close', 'INS(hc=|k=1|t=T1|ln=20000|nkf=|nkc=|nkfl=|d=typed|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F)');
        Observer.Expect('rows', 'hdrs:[] lines:[,1,T1,20000,,,,typed]');
        Observer.Verify();
    end;

    [Test]
    procedure M05_List_NewHostBlankKey()
    var
        P: TestPage "OAH Hosts Rich";
    begin
        Seed(1, 0, 0);
        P.OpenEdit();
        P.First();
        Step('open');
        P.New();
        Step('after host new');
        P.Lines.New();
        Step('after part new');
        P.Lines.Descr.SetValue('typed');
        Step('after type');
        P.Close();
        Step('close');
        Observer.Observe('rows', Rows());
        Observer.Expect('open', 'NEW(below=Yes,hostget=Yes,hc=H1|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H1, Kind: 1, Tag: T1, NKF: H1, NKC: C, NKFl: F);AGCR(H1/0);NEW(below=Yes,hostget=Yes,hc=H1|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H1, Kind: 1, Tag: T1, NKF: H1, NKC: C, NKFl: F);AGCR(H1/0);NEW(below=Yes,hostget=Yes,hc=H1|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: H1, Kind: 1, Tag: T1, NKF: H1, NKC: C, NKFl: F);AGCR(H1/0)');
        Observer.Expect('after host new', '');
        Observer.Expect('after part new', 'NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0)');
        Observer.Expect('after type', '');
        Observer.Expect('close', 'INS(hc=|k=1|t=T1|ln=20000|nkf=|nkc=|nkfl=|d=typed|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F)');
        Observer.Expect('rows', 'hdrs:[][H1] lines:[,1,T1,20000,,,,typed]');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainModal')]
    procedure M06_ModalRecordH1_LinesBoth()
    var
        Hdr: Record "OAH Hdr";
    begin
        Seed(2, 1, 1);
        Hdr.Get('H1');
        asserterror
        begin
            Page.RunModal(Page::"OAH Hosts Plain", Hdr);
            Error('done');
        end;
        Observer.ObserveError('end');
        Step('close');
        Observer.Expect('open', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('after next', 'AGR(H2/10000);AGR(H2/10000);AGCR(H2/10000)');
        Observer.Expect('part first', 'Yes');
        Observer.Expect('part hc', 'H2');
        Observer.Expect('after part first', '');
        Observer.Expect('end|text', 'done');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PlainModal')]
    procedure M07_ModalRecordH2_LinesBoth()
    var
        Hdr: Record "OAH Hdr";
    begin
        Seed(2, 1, 1);
        Hdr.Get('H2');
        asserterror
        begin
            Page.RunModal(Page::"OAH Hosts Plain", Hdr);
            Error('done');
        end;
        Observer.ObserveError('end');
        Step('close');
        Observer.Expect('open', 'AGR(H2/10000);AGR(H2/10000);AGCR(H2/10000)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('next', 'Yes');
        Observer.Expect('after next', 'AGR(H2/10000);AGR(H2/10000);AGCR(H2/10000)');
        Observer.Expect('part first', 'Yes');
        Observer.Expect('part hc', 'H2');
        Observer.Expect('after part first', '');
        Observer.Expect('end|text', 'done');
        Observer.Expect('end|code', 'Dialog');
        Observer.Expect('close', '');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure ZeroPlain(var P: TestPage "OAH Hosts Plain")
    begin
        Step('open');
        Observer.Observe('host', P.Code.Value());
        Observer.Observe('part first', Format(P.Lines.First()));
        Observer.Observe('part hc', P.Lines.HC.Value());
        Step('after part first');
        Observer.Observe('first', Format(P.First()));
        Step('after first');
    end;

    [ModalPageHandler]
    procedure ZeroRich(var P: TestPage "OAH Hosts Rich")
    begin
        Step('open');
        Observer.Observe('host', P.Code.Value());
        Observer.Observe('part first', Format(P.Lines.First()));
        Observer.Observe('part hc', P.Lines.HC.Value());
        Step('after part first');
        Observer.Observe('first', Format(P.First()));
        Step('after first');
    end;

    [ModalPageHandler]
    procedure PastPlain(var P: TestPage "OAH Hosts Plain")
    begin
        Step('open');
        Observer.Observe('first', Format(P.First()));
        Step('after first');
        Observer.Observe('next', Format(P.Next()));
        Observer.Observe('host', P.Code.Value());
        Step('after next');
        Observer.Observe('previous', Format(P.Previous()));
        Observer.Observe('host back', P.Code.Value());
        Step('after previous');
    end;

    [Test]
    [HandlerFunctions('ZeroPlain')]
    procedure M08_Modal_NoHostRows_Plain()
    var
        Hdr: Record "OAH Hdr";
    begin
        Seed(0, 0, 0);
        Page.RunModal(Page::"OAH Hosts Plain", Hdr);
        Step('close');
        Observer.Observe('rows', Rows());
        Observer.Expect('open', 'NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0)');
        Observer.Expect('host', '');
        Observer.Expect('part first', 'No');
        Observer.Expect('part hc', '');
        Observer.Expect('after part first', 'NEW(below=Yes,hostget=Yes,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'hdrs:[] lines:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('ZeroRich')]
    procedure M09_Modal_NoHostRows_Rich()
    var
        Hdr: Record "OAH Hdr";
    begin
        Seed(0, 0, 0);
        Page.RunModal(Page::"OAH Hosts Rich", Hdr);
        Step('close');
        Observer.Observe('rows', Rows());
        Observer.Expect('open', 'NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0)');
        Observer.Expect('host', '');
        Observer.Expect('part first', 'No');
        Observer.Expect('part hc', '');
        Observer.Expect('after part first', 'NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0);NEW(below=Yes,hostget=Yes,hc=|k=1|t=T1|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''', Kind: 1, Tag: T1, NKF: '''', NKC: C, NKFl: F);AGCR(/0)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'hdrs:[] lines:');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PastPlain')]
    procedure M10_Modal_OneHost_NextPastLast()
    var
        Hdr: Record "OAH Hdr";
    begin
        Seed(1, 1, 0);
        Page.RunModal(Page::"OAH Hosts Plain", Hdr);
        Step('close');
        Observer.Observe('rows', Rows());
        Observer.Expect('open', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('first', 'Yes');
        Observer.Expect('after first', '');
        Observer.Expect('next', 'Yes');
        Observer.Expect('host', '');
        Observer.Expect('after next', 'NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0);NEW(below=Yes,hostget=No,hc=|k=0|t=|ln=0|nkf=|nkc=|nkfl=|d=|f0=|f4=Header Code: '''');AGCR(/0)');
        Observer.Expect('previous', 'Yes');
        Observer.Expect('host back', 'H1');
        Observer.Expect('after previous', 'AGR(H1/10000);AGR(H1/10000);AGCR(H1/10000)');
        Observer.Expect('close', '');
        Observer.Expect('rows', 'hdrs:[H1] lines:[H1,1,T1,10000,H1,C,F,row H1]');
        Observer.Verify();
    end;
}
