// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: self-contained table 75572, codeunit 75573 (read log), list page 75574 and test codeunit 75575; Probe Observer 69160 (support app)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: TestPage.GoToKey on a list page that a test opens with Page.RunModal (handler: ModalPageHandler), for a table of 20 to 100 rows with the keys D01 to Dnn
//   (row counts 20, 21, 22, 30, 31, 40 to 46, 59 to 62 and 100) and a target at the highest key (the page sorts descending, the tests call it ToFirst), the lowest key (ToLast), in the middle, at D10, D21, D22, and a key that does not exist.
//   The page logs every OnAfterGetRecord (R) and OnAfterGetCurrRecord (C) call; repeated entries are written as R:D01*3 (three in a row). The handler records
//   the log when the page opens, the GoToKey result, the log of the GoToKey call, the key the TestPage stands on afterwards (No.), and what RunModal returns
//   and which record the caller sees after OK. Further tests call GoToKey twice (highest key then lowest, and the reverse) and call Next after GoToKey.
// Results: opening the page reads the first 21 rows (R:D01 to R:D21 once each) and stands on D01 (R:D01*3 then C:D01), whatever the row count. A table of up to
//   21 rows is fully read at that point: GoToKey then reads no new row and walks over the rows already loaded, each as R:Dnn*3,C:Dnn; the missing key walks over all of
//   them and returns No with the TestPage back on D01. A table of more than 21 rows first reads on from R:D21 (one R per further row, to the last row) and then walks
//   as above. GoToKey returns Yes and stands on the key for every key that exists in the matrix except Rows100_ToFirst (the last key D100): there GoToKey returns No and
//   the TestPage stands on D01. After OK the caller's record is the key the TestPage stands on. Two GoToKey calls in a row (highest key then lowest, and the reverse) both return Yes. Next after
//   GoToKey(D01) returns No; Next after a key in the middle returns Yes and stands on the key one below it. The read logs of the 100 row tests longer than 1500 characters
//   are not asserted (Ignore); the shorter logs of every other test are.
// BC versions: 27, 28, 29

table 75572 "GTK Doc"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Posting Date"; Date) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
        key(ByDate; "Posting Date") { }
    }
}

codeunit 75573 "GTK Doc Log"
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

    // The log of a long walk as numbers: length of the Take() text, number of R: and C: entries, and the first and last 30 characters.
    procedure TakeSummary() Result: Text
    var
        E: Text;
        Txt: Text;
        Reads: Integer;
        Currs: Integer;
        TailStart: Integer;
    begin
        foreach E in Entries do
            if E.StartsWith('R:') then
                Reads += 1
            else
                Currs += 1;
        Txt := Take();
        TailStart := StrLen(Txt) - 29;
        if TailStart < 1 then
            TailStart := 1;
        Result := StrSubstNo('len=%1 R=%2 C=%3 head=%4 tail=%5', StrLen(Txt), Reads, Currs, CopyStr(Txt, 1, 30), CopyStr(Txt, TailStart));
    end;
}

page 75574 "GTK Docs Desc"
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
        Log: Codeunit "GTK Doc Log";
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    var
        Log: Codeunit "GTK Doc Log";
    begin
        Log.Add('C:' + Rec."No.");
    end;
}

codeunit 75575 "GTK Modal GoToKey Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Seed(Rows: Integer)
    begin
        SeedWidth(Rows, 2);
    end;

    // Keys D01.. (Width 2) or D001.. (Width 3), zero padded; the posting date rises with the number.
    local procedure SeedWidth(Rows: Integer; Width: Integer)
    var
        Doc: Record "GTK Doc";
        i: Integer;
    begin
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, Width, StrSubstNo('<Integer,%1><Filler Character,0>', Width));
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    local procedure Pick(Rows: Integer; Wanted: Code[20]; Second: Code[20]; DoNext: Boolean)
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
    begin
        Seed(Rows);
        Log.Setup(Wanted, Second, DoNext);
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    local procedure PickWidth(Rows: Integer; Width: Integer; Wanted: Code[20])
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
    begin
        SeedWidth(Rows, Width);
        Log.Setup(Wanted, '', false);
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    // Kind 1 (out of text order): keys D01.. for rows 1 to Rows - 1 and the key D100 for the row with the highest posting date.
    // Kind 2 (scrambled): keys D001.., the posting date of row i is 20260101D + ((7 * i) mod Rows) + 1, so the view order is not the key order.
    local procedure PickKind(Kind: Integer; Rows: Integer; Wanted: Code[20])
    var
        Seeder: Record "GTK Doc";
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
        i: Integer;
    begin
        Seeder.DeleteAll();
        for i := 1 to Rows do begin
            if Kind = 1 then begin
                if i < Rows then
                    Seeder."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>')
                else
                    Seeder."No." := 'D100';
                Seeder."Posting Date" := 20260101D + i;
            end else begin
                Seeder."No." := 'D' + Format(i, 3, '<Integer,3><Filler Character,0>');
                Seeder."Posting Date" := 20260101D + ((7 * i) mod Rows) + 1;
            end;
            Seeder.Insert();
        end;
        Log.Setup(Wanted, '', false);
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [ModalPageHandler]
    procedure SummaryHandler(var Docs: TestPage "GTK Docs Desc")
    var
        Log: Codeunit "GTK Doc Log";
    begin
        Observer.Observe('opening log', Log.Take());
        Observer.Observe('GoToKey', Format(Docs.GoToKey(Log.WantedNo())));
        Observer.Observe('GoToKey summary', Log.TakeSummary());
        Observer.Observe('current', Docs.No.Value());
        Docs.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure PickHandler(var Docs: TestPage "GTK Docs Desc")
    var
        Log: Codeunit "GTK Doc Log";
    begin
        Observer.Observe('opening log', Log.Take());
        Observer.Observe('GoToKey', Format(Docs.GoToKey(Log.WantedNo())));
        Observer.Observe('GoToKey log', Log.Take());
        Observer.Observe('current', Docs.No.Value());
        if Log.SecondNo() <> '' then begin
            Observer.Observe('GoToKey2', Format(Docs.GoToKey(Log.SecondNo())));
            Observer.Observe('GoToKey2 log', Log.Take());
            Observer.Observe('current2', Docs.No.Value());
        end;
        if Log.WantNext() then begin
            Observer.Observe('Next', Format(Docs.Next()));
            Observer.Observe('Next log', Log.Take());
            Observer.Observe('current3', Docs.No.Value());
        end;
        Docs.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows20_ToFirst()
    begin
        Pick(20, 'D20', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D20*3,C:D20');
        Observer.Expect('current', 'D20');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows20_ToLast()
    begin
        Pick(20, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows20_ToMid()
    begin
        Pick(20, 'D11', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11');
        Observer.Expect('current', 'D11');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D11');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows20_ToD10()
    begin
        Pick(20, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows20_ToMissing()
    begin
        Pick(20, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows21_ToFirst()
    begin
        Pick(21, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows21_ToLast()
    begin
        Pick(21, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows21_ToMid()
    begin
        Pick(21, 'D11', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11');
        Observer.Expect('current', 'D11');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D11');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows21_ToD10()
    begin
        Pick(21, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows21_ToMissing()
    begin
        Pick(21, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToFirst()
    begin
        Pick(22, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToLast()
    begin
        Pick(22, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToD21()
    begin
        Pick(22, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToMid()
    begin
        Pick(22, 'D12', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12');
        Observer.Expect('current', 'D12');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D12');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToD10()
    begin
        Pick(22, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows22_ToMissing()
    begin
        Pick(22, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToFirst()
    begin
        Pick(30, 'D30', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToLast()
    begin
        Pick(30, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToD22()
    begin
        Pick(30, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToD21()
    begin
        Pick(30, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToMid()
    begin
        Pick(30, 'D16', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16');
        Observer.Expect('current', 'D16');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToD10()
    begin
        Pick(30, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_ToMissing()
    begin
        Pick(30, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToFirst()
    begin
        Pick(31, 'D31', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31');
        Observer.Expect('current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToLast()
    begin
        Pick(31, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToD22()
    begin
        Pick(31, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToD21()
    begin
        Pick(31, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToMid()
    begin
        Pick(31, 'D16', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16');
        Observer.Expect('current', 'D16');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D16');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToD10()
    begin
        Pick(31, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows31_ToMissing()
    begin
        Pick(31, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToFirst()
    begin
        Pick(40, 'D40', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40');
        Observer.Expect('current', 'D40');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToLast()
    begin
        Pick(40, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToD22()
    begin
        Pick(40, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToD21()
    begin
        Pick(40, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToD10()
    begin
        Pick(40, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows40_ToMissing()
    begin
        Pick(40, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToFirst()
    begin
        Pick(41, 'D41', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41');
        Observer.Expect('current', 'D41');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D41');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToLast()
    begin
        Pick(41, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToD22()
    begin
        Pick(41, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToD21()
    begin
        Pick(41, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToD10()
    begin
        Pick(41, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows41_ToMissing()
    begin
        Pick(41, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToFirst()
    begin
        Pick(42, 'D42', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42');
        Observer.Expect('current', 'D42');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D42');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToLast()
    begin
        Pick(42, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToD22()
    begin
        Pick(42, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToD21()
    begin
        Pick(42, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToD10()
    begin
        Pick(42, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows42_ToMissing()
    begin
        Pick(42, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToFirst()
    begin
        Pick(43, 'D43', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43');
        Observer.Expect('current', 'D43');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D43');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToLast()
    begin
        Pick(43, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToD22()
    begin
        Pick(43, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToD21()
    begin
        Pick(43, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToD10()
    begin
        Pick(43, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows43_ToMissing()
    begin
        Pick(43, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToFirst()
    begin
        Pick(44, 'D44', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44');
        Observer.Expect('current', 'D44');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D44');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToLast()
    begin
        Pick(44, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToD22()
    begin
        Pick(44, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToD21()
    begin
        Pick(44, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToMid()
    begin
        Pick(44, 'D23', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23');
        Observer.Expect('current', 'D23');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D23');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToD10()
    begin
        Pick(44, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows44_ToMissing()
    begin
        Pick(44, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToFirst()
    begin
        Pick(45, 'D45', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45');
        Observer.Expect('current', 'D45');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D45');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToLast()
    begin
        Pick(45, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToD22()
    begin
        Pick(45, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToD21()
    begin
        Pick(45, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToMid()
    begin
        Pick(45, 'D23', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23');
        Observer.Expect('current', 'D23');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D23');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToD10()
    begin
        Pick(45, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_ToMissing()
    begin
        Pick(45, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToFirst()
    begin
        Pick(46, 'D46', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46');
        Observer.Expect('current', 'D46');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D46');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToLast()
    begin
        Pick(46, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToD22()
    begin
        Pick(46, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToD21()
    begin
        Pick(46, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToMid()
    begin
        Pick(46, 'D24', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24');
        Observer.Expect('current', 'D24');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D24');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToD10()
    begin
        Pick(46, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows46_ToMissing()
    begin
        Pick(46, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToFirst()
    begin
        Pick(59, 'D59', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59');
        Observer.Expect('current', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToLast()
    begin
        Pick(59, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToD22()
    begin
        Pick(59, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToD21()
    begin
        Pick(59, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToMid()
    begin
        Pick(59, 'D30', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToD10()
    begin
        Pick(59, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows59_ToMissing()
    begin
        Pick(59, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToFirst()
    begin
        Pick(60, 'D60', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('current', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToLast()
    begin
        Pick(60, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToD22()
    begin
        Pick(60, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToD21()
    begin
        Pick(60, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToMid()
    begin
        Pick(60, 'D31', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31');
        Observer.Expect('current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToD10()
    begin
        Pick(60, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_ToMissing()
    begin
        Pick(60, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToFirst()
    begin
        Pick(61, 'D61', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61');
        Observer.Expect('current', 'D61');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D61');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToLast()
    begin
        Pick(61, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToD22()
    begin
        Pick(61, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToD21()
    begin
        Pick(61, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToMid()
    begin
        Pick(61, 'D31', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31');
        Observer.Expect('current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToD10()
    begin
        Pick(61, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows61_ToMissing()
    begin
        Pick(61, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToFirst()
    begin
        Pick(62, 'D62', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62');
        Observer.Expect('current', 'D62');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D62');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToLast()
    begin
        Pick(62, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToD22()
    begin
        Pick(62, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToD21()
    begin
        Pick(62, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToMid()
    begin
        Pick(62, 'D32', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32');
        Observer.Expect('current', 'D32');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D32');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToD10()
    begin
        Pick(62, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows62_ToMissing()
    begin
        Pick(62, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToFirst()
    begin
        Pick(100, 'D100', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToLast()
    begin
        Pick(100, 'D01', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToD22()
    begin
        Pick(100, 'D22', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToD21()
    begin
        Pick(100, 'D21', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows100_ToMid()
    begin
        Pick(100, 'D51', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60,R:D61,R:D62,R:D63,R:D64,R:D65,R:D66,R:D67,R:D68,R:D69,R:D70,R:D71,R:D72,R:D73,R:D74,R:D75,R:D76,R:D77,R:D78,R:D79,R:D80,R:D81,R:D82,R:D83,R:D84,R:D85,R:D86,R:D87,R:D88,R:D89,R:D90,R:D91,R:D92,R:D93,R:D94,R:D95,R:D96,R:D97,R:D98,R:D99,R:D***3,C:D**,R:D99*3,C:D99,R:D98*3,C:D98,R:D97*3,C:D97,R:D96*3,C:D96,R:D95*3,C:D95,R:D94*3,C:D94,R:D93*3,C:D93,R:D92*3,C:D92,R:D91*3,C:D91,R:D90*3,C:D90,R:D89*3,C:D89,R:D88*3,C:D88,R:D87*3,C:D87,R:D86*3,C:D86,R:D85*3,C:D85,R:D84*3,C:D84,R:D83*3,C:D83,R:D82*3,C:D82,R:D81*3,C:D81,R:D80*3,C:D80,R:D79*3,C:D79,R:D78*3,C:D78,R:D77*3,C:D77,R:D76*3,C:D76,R:D75*3,C:D75,R:D74*3,C:D74,R:D73*3,C:D73,R:D72*3,C:D72,R:D71*3,C:D71,R:D70*3,C:D70,R:D69*3,C:D69,R:D68*3,C:D68,R:D67*3,C:D67,R:D66*3,C:D66,R:D65*3,C:D65,R:D64*3,C:D64,R:D63*3,C:D63,R:D62*3,C:D62,R:D61*3,C:D61,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51');
        Observer.Expect('current', 'D51');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D51');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToD10()
    begin
        Pick(100, 'D10', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToMissing()
    begin
        Pick(100, 'Z999', '', false);
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_Last_Then_First()
    begin
        Pick(30, 'D01', 'D30', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D30*3,C:D30');
        Observer.Expect('current2', 'D30');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D30');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_First_Then_Last()
    begin
        Pick(30, 'D30', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_Last_Then_Next()
    begin
        Pick(30, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_Mid_Then_Next()
    begin
        Pick(30, 'D15', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('current', 'D15');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D14*3,C:D14');
        Observer.Expect('current3', 'D14');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D14');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows30_First_Then_Next()
    begin
        Pick(30, 'D30', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30*3,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D29*3,C:D29');
        Observer.Expect('current3', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_Last_Then_First()
    begin
        Pick(45, 'D01', 'D45', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D45*3,C:D45');
        Observer.Expect('current2', 'D45');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D45');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_First_Then_Last()
    begin
        Pick(45, 'D45', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45');
        Observer.Expect('current', 'D45');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_Last_Then_Next()
    begin
        Pick(45, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_Mid_Then_Next()
    begin
        Pick(45, 'D22', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D21*3,C:D21');
        Observer.Expect('current3', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows45_First_Then_Next()
    begin
        Pick(45, 'D45', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45*3,C:D45');
        Observer.Expect('current', 'D45');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D44*3,C:D44');
        Observer.Expect('current3', 'D44');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D44');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_Last_Then_First()
    begin
        Pick(60, 'D01', 'D60', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D60*3,C:D60');
        Observer.Expect('current2', 'D60');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D60');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_First_Then_Last()
    begin
        Pick(60, 'D60', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('current', 'D60');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_Last_Then_Next()
    begin
        Pick(60, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30,R:D29*3,C:D29,R:D28*3,C:D28,R:D27*3,C:D27,R:D26*3,C:D26,R:D25*3,C:D25,R:D24*3,C:D24,R:D23*3,C:D23,R:D22*3,C:D22,R:D21*3,C:D21,R:D20*3,C:D20,R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_Mid_Then_Next()
    begin
        Pick(60, 'D30', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60,R:D59*3,C:D59,R:D58*3,C:D58,R:D57*3,C:D57,R:D56*3,C:D56,R:D55*3,C:D55,R:D54*3,C:D54,R:D53*3,C:D53,R:D52*3,C:D52,R:D51*3,C:D51,R:D50*3,C:D50,R:D49*3,C:D49,R:D48*3,C:D48,R:D47*3,C:D47,R:D46*3,C:D46,R:D45*3,C:D45,R:D44*3,C:D44,R:D43*3,C:D43,R:D42*3,C:D42,R:D41*3,C:D41,R:D40*3,C:D40,R:D39*3,C:D39,R:D38*3,C:D38,R:D37*3,C:D37,R:D36*3,C:D36,R:D35*3,C:D35,R:D34*3,C:D34,R:D33*3,C:D33,R:D32*3,C:D32,R:D31*3,C:D31,R:D30*3,C:D30');
        Observer.Expect('current', 'D30');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D29*3,C:D29');
        Observer.Expect('current3', 'D29');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D29');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows60_First_Then_Next()
    begin
        Pick(60, 'D60', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D21,R:D22,R:D23,R:D24,R:D25,R:D26,R:D27,R:D28,R:D29,R:D30,R:D31,R:D32,R:D33,R:D34,R:D35,R:D36,R:D37,R:D38,R:D39,R:D40,R:D41,R:D42,R:D43,R:D44,R:D45,R:D46,R:D47,R:D48,R:D49,R:D50,R:D51,R:D52,R:D53,R:D54,R:D55,R:D56,R:D57,R:D58,R:D59,R:D60*3,C:D60');
        Observer.Expect('current', 'D60');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D59*3,C:D59');
        Observer.Expect('current3', 'D59');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D59');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_ToFirst()
    begin
        Pick(2, 'D02', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_ToLast()
    begin
        Pick(2, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_ToMissing()
    begin
        Pick(2, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_Last_Then_First()
    begin
        Pick(2, 'D01', 'D02', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D02*3,C:D02');
        Observer.Expect('current2', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_First_Then_Last()
    begin
        Pick(2, 'D02', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_Last_Then_Next()
    begin
        Pick(2, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows2_First_Then_Next()
    begin
        Pick(2, 'D02', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D02*3,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D01*3,C:D01');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_ToFirst()
    begin
        Pick(3, 'D03', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03');
        Observer.Expect('current', 'D03');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D03');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_ToLast()
    begin
        Pick(3, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_ToMid()
    begin
        Pick(3, 'D02', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_ToMissing()
    begin
        Pick(3, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_Last_Then_First()
    begin
        Pick(3, 'D01', 'D03', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D03*3,C:D03');
        Observer.Expect('current2', 'D03');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D03');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_First_Then_Last()
    begin
        Pick(3, 'D03', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03');
        Observer.Expect('current', 'D03');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_Last_Then_Next()
    begin
        Pick(3, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_Mid_Then_Next()
    begin
        Pick(3, 'D02', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03,R:D02*3,C:D02');
        Observer.Expect('current', 'D02');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D01*3,C:D01');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows3_First_Then_Next()
    begin
        Pick(3, 'D03', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D03*3,C:D03');
        Observer.Expect('current', 'D03');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D02*3,C:D02');
        Observer.Expect('current3', 'D02');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D02');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_ToFirst()
    begin
        Pick(6, 'D06', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06');
        Observer.Expect('current', 'D06');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D06');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_ToLast()
    begin
        Pick(6, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_ToMid()
    begin
        Pick(6, 'D04', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04');
        Observer.Expect('current', 'D04');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D04');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_ToMissing()
    begin
        Pick(6, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_Last_Then_First()
    begin
        Pick(6, 'D01', 'D06', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D06*3,C:D06');
        Observer.Expect('current2', 'D06');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D06');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_First_Then_Last()
    begin
        Pick(6, 'D06', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06');
        Observer.Expect('current', 'D06');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_Last_Then_Next()
    begin
        Pick(6, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_Mid_Then_Next()
    begin
        Pick(6, 'D04', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04');
        Observer.Expect('current', 'D04');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D03*3,C:D03');
        Observer.Expect('current3', 'D03');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D03');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows6_First_Then_Next()
    begin
        Pick(6, 'D06', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D06*3,C:D06');
        Observer.Expect('current', 'D06');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D05*3,C:D05');
        Observer.Expect('current3', 'D05');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D05');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_ToFirst()
    begin
        Pick(19, 'D19', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19');
        Observer.Expect('current', 'D19');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D19');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_ToLast()
    begin
        Pick(19, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_ToMid()
    begin
        Pick(19, 'D10', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_ToMissing()
    begin
        Pick(19, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_Last_Then_First()
    begin
        Pick(19, 'D01', 'D19', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D19*3,C:D19');
        Observer.Expect('current2', 'D19');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D19');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_First_Then_Last()
    begin
        Pick(19, 'D19', 'D01', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19');
        Observer.Expect('current', 'D19');
        Observer.Expect('GoToKey2', 'Yes');
        Observer.Expect('GoToKey2 log', 'R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current2', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_Last_Then_Next()
    begin
        Pick(19, 'D01', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10,R:D09*3,C:D09,R:D08*3,C:D08,R:D07*3,C:D07,R:D06*3,C:D06,R:D05*3,C:D05,R:D04*3,C:D04,R:D03*3,C:D03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('Next', 'No');
        Observer.Expect('Next log', '');
        Observer.Expect('current3', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_Mid_Then_Next()
    begin
        Pick(19, 'D10', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19,R:D18*3,C:D18,R:D17*3,C:D17,R:D16*3,C:D16,R:D15*3,C:D15,R:D14*3,C:D14,R:D13*3,C:D13,R:D12*3,C:D12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D09*3,C:D09');
        Observer.Expect('current3', 'D09');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D09');
        Observer.Verify();
    end;



    [Test]
    [HandlerFunctions('PickHandler')]
    procedure RunModalGoToKey_Rows19_First_Then_Next()
    begin
        Pick(19, 'D19', '', true);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey log', 'R:D19*3,C:D19');
        Observer.Expect('current', 'D19');
        Observer.Expect('Next', 'Yes');
        Observer.Expect('Next log', 'R:D18*3,C:D18');
        Observer.Expect('current3', 'D18');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D18');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToFirst()
    begin
        PickWidth(80, 2, 'D80');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToLast()
    begin
        PickWidth(80, 2, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToMid()
    begin
        PickWidth(80, 2, 'D40');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToMissing()
    begin
        PickWidth(80, 2, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToFirst()
    begin
        PickWidth(99, 2, 'D99');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToLast()
    begin
        PickWidth(99, 2, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToMid()
    begin
        PickWidth(99, 2, 'D49');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToMissing()
    begin
        PickWidth(99, 2, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToFirst()
    begin
        PickWidth(21, 3, 'D021');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToLast()
    begin
        PickWidth(21, 3, 'D001');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToMid()
    begin
        PickWidth(21, 3, 'D010');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToMissing()
    begin
        PickWidth(21, 3, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToFirst()
    begin
        PickWidth(62, 3, 'D062');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToLast()
    begin
        PickWidth(62, 3, 'D001');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToMid()
    begin
        PickWidth(62, 3, 'D031');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToMissing()
    begin
        PickWidth(62, 3, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToFirst()
    begin
        PickWidth(80, 3, 'D080');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToLast()
    begin
        PickWidth(80, 3, 'D001');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToMid()
    begin
        PickWidth(80, 3, 'D040');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToMissing()
    begin
        PickWidth(80, 3, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToFirst()
    begin
        PickWidth(99, 3, 'D099');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToLast()
    begin
        PickWidth(99, 3, 'D001');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToMid()
    begin
        PickWidth(99, 3, 'D049');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToMissing()
    begin
        PickWidth(99, 3, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToFirst()
    begin
        PickWidth(100, 3, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToLast()
    begin
        PickWidth(100, 3, 'D001');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToMid()
    begin
        PickWidth(100, 3, 'D050');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToMissing()
    begin
        PickWidth(100, 3, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToFirst()
    begin
        PickKind(1, 12, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToLast()
    begin
        PickKind(1, 12, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToMid()
    begin
        PickKind(1, 12, 'D06');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToMissing()
    begin
        PickKind(1, 12, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToFirst()
    begin
        PickKind(1, 30, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToLast()
    begin
        PickKind(1, 30, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToMid()
    begin
        PickKind(1, 30, 'D15');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToMissing()
    begin
        PickKind(1, 30, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToFirst()
    begin
        PickKind(2, 12, 'D005');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToLast()
    begin
        PickKind(2, 12, 'D012');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToMid()
    begin
        PickKind(2, 12, 'D006');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToMissing()
    begin
        PickKind(2, 12, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToFirst()
    begin
        PickKind(2, 30, 'D017');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToLast()
    begin
        PickKind(2, 30, 'D030');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToMid()
    begin
        PickKind(2, 30, 'D015');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToMissing()
    begin
        PickKind(2, 30, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToFirst()
    begin
        PickKind(1, 40, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToLast()
    begin
        PickKind(1, 40, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToMid()
    begin
        PickKind(1, 40, 'D20');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToMissing()
    begin
        PickKind(1, 40, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToFirst()
    begin
        PickKind(1, 62, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToLast()
    begin
        PickKind(1, 62, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToMid()
    begin
        PickKind(1, 62, 'D31');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToMissing()
    begin
        PickKind(1, 62, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToFirst()
    begin
        PickKind(1, 80, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToLast()
    begin
        PickKind(1, 80, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToMid()
    begin
        PickKind(1, 80, 'D40');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToMissing()
    begin
        PickKind(1, 80, 'Z999');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToFirst()
    begin
        PickKind(1, 99, 'D100');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToLast()
    begin
        PickKind(1, 99, 'D01');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToMid()
    begin
        PickKind(1, 99, 'D49');
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToMissing()
    begin
        PickKind(1, 99, 'Z999');
        Observer.Finish();
    end;
}
