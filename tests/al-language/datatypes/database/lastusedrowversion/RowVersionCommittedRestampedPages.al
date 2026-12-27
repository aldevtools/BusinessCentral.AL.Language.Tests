// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-system-fields
// Scope: in-scope
// Fixtures used: Probe Observer (69160); tables 88520 and 88521 of RowVersionCommittedRestampedMany.al; own page 88521 and codeunit 88524
// Probe: finds on SystemRowVersion from the place of a record buffer that reached them through a page (AL Runner PR 10936).
// The rows are those of RowVersionCommittedRestampedMany.al. OneSend: ids 50, 40, 30, 20, 10 inserted before one write of another table,
// so 50 is the first row of the send and 10 the last. TwoSends: ids 40 and 20, each sent alone. Id 25 is inserted afterwards.
// Each result reads: Find('=') Find('>') Find('<') Next() Id-after-Next.
// Measured on BC 28.5 (standalone app):
// - A page given the inserting buffer (SetRecord, or Page.Run in OnOpenPage) finds from the same place as the Record: above every row
//   of the send for its first row, at the row itself for the last row and for a row sent alone. GetRecord of a page that did not run
//   hands back that buffer.
// - GetRecord after RunModal hands back the row as read, so the find starts at that row.
// BC versions: 27+

// local object: a page finds from the place of its record.
page 88521 "RCM Card"
{
    PageType = Card;
    SourceTable = "RCM Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { ApplicationArea = All; }
            field(Found; FoundAtOpen) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        FoundAtOpen := Finds(Rec);
    end;

    var
        FoundAtOpen: Text;

    procedure FindsFromRec(): Text
    begin
        exit(Finds(Rec));
    end;

    procedure Finds(var From: Record "RCM Row"): Text
    var
        Row: Record "RCM Row";
        Result: Text;
        Steps: Integer;
    begin
        Row := From;
        Row.SetCurrentKey(SystemRowVersion);
        if Row.Find('=') then
            Result := Format(Row.Id)
        else
            Result := 'no';
        Row := From;
        if Row.Find('>') then
            Result += ' ' + Format(Row.Id)
        else
            Result += ' no';
        Row := From;
        if Row.Find('<') then
            Result += ' ' + Format(Row.Id)
        else
            Result += ' no';
        Row := From;
        Steps := Row.Next();
        exit(Result + ' ' + Format(Steps) + ' ' + Format(Row.Id));
    end;
}

// local object: the scenario steps of this file. Its own copy, so that these tests do not reach the SingleInstance "RCM Collect"
// of the other test codeunit.
codeunit 88524 "RCM Page Scenario"
{
    procedure OneSend(var Buf: Record "RCM Row"; BufId: Integer; var Mark0: BigInteger; var Mark1: BigInteger)
    begin
        Clear();
        Mark0 := LastUsedRowVersion();
        Insert(Buf, BufId, 50);
        Insert(Buf, BufId, 40);
        Insert(Buf, BufId, 30);
        Insert(Buf, BufId, 20);
        Insert(Buf, BufId, 10);
        Send(1);
        Finish(Mark1);
    end;

    procedure TwoSends(var Buf: Record "RCM Row"; BufId: Integer; var Mark0: BigInteger; var Mark1: BigInteger)
    begin
        Clear();
        Mark0 := LastUsedRowVersion();
        Insert(Buf, BufId, 40);
        Send(1);
        Insert(Buf, BufId, 20);
        Send(2);
        Finish(Mark1);
    end;

    local procedure Clear()
    var
        Row: Record "RCM Row";
        Other: Record "RCM Other";
    begin
        Row.DeleteAll();
        Other.DeleteAll();
        Commit();
    end;

    local procedure Insert(var Buf: Record "RCM Row"; BufId: Integer; Id: Integer)
    var
        Row: Record "RCM Row";
    begin
        if Id = BufId then begin
            Buf.Init();
            Buf.Id := Id;
            Buf.Amount := Id;
            Buf.Insert();
        end else begin
            Row.Init();
            Row.Id := Id;
            Row.Amount := Id;
            Row.Insert();
        end;
    end;

    local procedure Send(OtherId: Integer)
    var
        Other: Record "RCM Other";
    begin
        Other.Id := OtherId;
        Other.Insert();
        Other.V := 1;
        Other.Modify();
        Commit();
    end;

    local procedure Finish(var Mark1: BigInteger)
    var
        Row: Record "RCM Row";
    begin
        Mark1 := LastUsedRowVersion();
        Row.Init();
        Row.Id := 25;
        Row.Amount := 25;
        Row.Insert();
        Commit();
    end;
}

codeunit 88523 "RCM Page Find Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        ShownAtOpen: Text;

    [Test]
    procedure OneSend_SetRecord_PageProcedure_FirstRow()
    begin
        SetRecordPageProcedure(false, 50, 'no 25 10 1 25');
    end;

    [Test]
    procedure OneSend_SetRecord_PageProcedure_LastRow()
    begin
        SetRecordPageProcedure(false, 10, '10 25 20 1 25');
    end;

    [Test]
    procedure TwoSends_SetRecord_PageProcedure_SentAlone()
    begin
        SetRecordPageProcedure(true, 40, '40 20 no 1 20');
    end;

    [Test]
    procedure OneSend_SetRecord_GetRecord_FirstRow()
    var
        Observer: Codeunit "Probe Observer";
        Buf: Record "RCM Row";
        Got: Record "RCM Row";
        Card: Page "RCM Card";
    begin
        Setup(Buf, false, 50);
        Card.SetRecord(Buf);
        Card.GetRecord(Got);
        Observer.Observe('finds', Card.Finds(Got));
        Observer.Expect('finds', 'no 25 10 1 25');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('CardShown')]
    procedure OneSend_PageRun_OnOpenPage_FirstRow()
    begin
        PageRunOnOpenPage(false, 50, 'no 25 10 1 25');
    end;

    [Test]
    [HandlerFunctions('CardShown')]
    procedure OneSend_PageRun_OnOpenPage_LastRow()
    begin
        PageRunOnOpenPage(false, 10, '10 25 20 1 25');
    end;

    [Test]
    [HandlerFunctions('CardShown')]
    procedure TwoSends_PageRun_OnOpenPage_SentAlone()
    begin
        PageRunOnOpenPage(true, 40, '40 20 no 1 20');
    end;

    [Test]
    [HandlerFunctions('CardOk')]
    procedure OneSend_RunModal_GetRecord_FirstRow()
    var
        Observer: Codeunit "Probe Observer";
        Buf: Record "RCM Row";
        Got: Record "RCM Row";
        Card: Page "RCM Card";
    begin
        Setup(Buf, false, 50);
        Card.SetRecord(Buf);
        Card.RunModal();
        Card.GetRecord(Got);
        Observer.Observe('finds', Card.Finds(Got));
        Observer.Expect('finds', '50 40 no 1 40');
        Observer.Verify();
    end;

    local procedure Setup(var Buf: Record "RCM Row"; TwoSends: Boolean; BufId: Integer)
    var
        Scenario: Codeunit "RCM Page Scenario";
        Mark0: BigInteger;
        Mark1: BigInteger;
    begin
        if TwoSends then
            Scenario.TwoSends(Buf, BufId, Mark0, Mark1)
        else
            Scenario.OneSend(Buf, BufId, Mark0, Mark1);
    end;

    local procedure SetRecordPageProcedure(TwoSends: Boolean; BufId: Integer; Want: Text)
    var
        Observer: Codeunit "Probe Observer";
        Buf: Record "RCM Row";
        Card: Page "RCM Card";
    begin
        Setup(Buf, TwoSends, BufId);
        Card.SetRecord(Buf);
        Observer.Observe('finds', Card.FindsFromRec());
        Observer.Expect('finds', Want);
        Observer.Verify();
    end;

    local procedure PageRunOnOpenPage(TwoSends: Boolean; BufId: Integer; Want: Text)
    var
        Observer: Codeunit "Probe Observer";
        Buf: Record "RCM Row";
    begin
        Setup(Buf, TwoSends, BufId);
        ShownAtOpen := '';
        Page.Run(Page::"RCM Card", Buf);
        Observer.Observe('finds', ShownAtOpen);
        Observer.Expect('finds', Want);
        Observer.Verify();
    end;

    [PageHandler]
    procedure CardShown(var Card: TestPage "RCM Card")
    begin
        ShownAtOpen := Card.Found.Value();
    end;

    [ModalPageHandler]
    procedure CardOk(var Card: TestPage "RCM Card")
    begin
        Card.OK().Invoke();
    end;
}
