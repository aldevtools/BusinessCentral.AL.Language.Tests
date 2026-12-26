// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: self-contained table 75572, codeunit 75573 (read log), list page 75574 and test codeunit 75575; Probe Observer 69160 (support app)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: TestPage.GoToKey on a list page that a test opens with Page.RunModal (handler: ModalPageHandler). The page sorts descending by posting date (the tests call the row with the highest date
//   ToFirst and the lowest ToLast) and logs every OnAfterGetRecord (R) and OnAfterGetCurrRecord (C) call; repeated entries are written as R:D01*3. The handler records the log when the page opens, the GoToKey
//   result, the log of the GoToKey call (or its length and counts, "summary", for long logs), the key the TestPage stands on afterwards (No.), and what RunModal returns and which record the caller sees after OK.
//   Tables measured: keys D01 to Dnn (two digits) with 2, 3, 6, 19, 20, 21, 22, 30, 31, 40 to 46, 59 to 62, 100 rows (Rows<n>), a posting date that rises with the key. W2 and W3: keys of two or three digits
//   (W2: D01 with 80 and 99 rows; W3: D001 with 21, 62, 80, 99 and 100 rows). Over<n> (12, 30, 40, 62, 80, 99, 100 rows): the key D100 for the row with the highest date, keys D01.. for the others, so the key text order and the view order differ.
//   Scr<n> (12, 30, 62, 99, 100, 101 rows): keys D001.. and posting dates scrambled (date of row i = 7 * i mod n + 1), so the view order is unrelated to the key order. Targets: highest and lowest date, a middle
//   row, a missing key (Z999); the Rows tables also D10, D21, D22. Further tests call GoToKey twice (highest then lowest, and the reverse) and Next after GoToKey.
// Results: opening the page reads the first 21 rows (R:D01 to R:D21 once each) and stands on D01, the last row of the descending view (R:D01*3 then C:D01), whatever the row count. A table of up to 21 rows is fully read at that point: GoToKey
//   then reads no new row and walks over the rows already loaded, each as R:Dnn*3,C:Dnn. A table of more than 21 rows first reads on from R:D21 and then walks as above. GoToKey returns Yes and stands on the
//   key for every key that exists, and No for a key that does not exist, with the TestPage back on the row it opened on (the missing key walks over every row). This holds in every table above: it does not depend
//   on the row count (2 to 101), on the key text order (Over<n>, Scr<n>) or on the digits of the key (W2, W3). After OK the caller's record is the key the TestPage stands on.
//   Rows100 looks like an exception but is not: Format(100, 2, '<Integer,2>...') gives ** (the number does not fit the
//   length), so the 100th key of Rows100 is D** (it sorts before D01), not D100. The target D100 did not exist (Rows100_ToD100Absent returns No, as for any missing key); the target D** exists
//   (Rows100_ToStarKey returns Yes) and SeedKeys_Width2_Rows100 pins the Format results and the keys. Two GoToKey calls in a row both return Yes. Next after GoToKey(D01) returns No; Next after a key in the middle returns Yes and stands on the key
//   one below it. Every read log is asserted, the long ones of the 100 row tests by length, number of R and C entries, head and tail (the summary).
// Version differences: none.
// Route: this page opens through RunModal with a handler on a view sorted descending, and its open reads the first 21 rows. The long-list-open files open a list page with OpenView or OpenEdit and read rows 1 to 20; the two routes differ and no cell compares them.
// BC versions: 27, 28, 29
// local object: the table, the two log codeunits and the two pages are this probe's own fixtures (no shared fixture has a page with a read log); the Steps file reuses table 75572.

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
    procedure RunModalGoToKey_Rows100_ToD100Absent()
    begin
        Pick(100, 'D100', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1873 R=379 C=100 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    // The 100th key written by Seed is D** (Format(100, 2, ...) overflows to **), not D100.
    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToStarKey()
    begin
        Pick(100, 'D**', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=487 R=82 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=:D97,R:D98,R:D99,R:D***3,C:D**');
        Observer.Expect('current', 'D**');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D**');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToLast()
    begin
        Pick(100, 'D01', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1873 R=379 C=100 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToD22()
    begin
        Pick(100, 'D22', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1579 R=316 C=79 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=24,R:D23*3,C:D23,R:D22*3,C:D22');
        Observer.Expect('current', 'D22');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D22');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToD21()
    begin
        Pick(100, 'D21', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1593 R=319 C=80 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=23,R:D22*3,C:D22,R:D21*3,C:D21');
        Observer.Expect('current', 'D21');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D21');
        Observer.Verify();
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
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1747 R=352 C=91 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=12,R:D11*3,C:D11,R:D10*3,C:D10');
        Observer.Expect('current', 'D10');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D10');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Rows100_ToMissing()
    begin
        Pick(100, 'Z999', '', false);
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1873 R=379 C=100 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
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
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=367 R=62 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=:D77,R:D78,R:D79,R:D80*3,C:D80');
        Observer.Expect('current', 'D80');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D80');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToLast()
    begin
        PickWidth(80, 2, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1473 R=299 C=80 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToMid()
    begin
        PickWidth(80, 2, 'D40');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=927 R=182 C=41 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=42,R:D41*3,C:D41,R:D40*3,C:D40');
        Observer.Expect('current', 'D40');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows80_ToMissing()
    begin
        PickWidth(80, 2, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1473 R=299 C=80 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToFirst()
    begin
        PickWidth(99, 2, 'D99');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=481 R=81 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=:D96,R:D97,R:D98,R:D99*3,C:D99');
        Observer.Expect('current', 'D99');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D99');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToLast()
    begin
        PickWidth(99, 2, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1853 R=375 C=99 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToMid()
    begin
        PickWidth(99, 2, 'D49');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1181 R=231 C=51 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=51,R:D50*3,C:D50,R:D49*3,C:D49');
        Observer.Expect('current', 'D49');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D49');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W2_Rows99_ToMissing()
    begin
        PickWidth(99, 2, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1853 R=375 C=99 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToFirst()
    begin
        PickWidth(21, 3, 'D021');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=15 R=3 C=1 head=R:D021*3,C:D021 tail=R:D021*3,C:D021');
        Observer.Expect('current', 'D021');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D021');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToLast()
    begin
        PickWidth(21, 3, 'D001');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=335 R=63 C=21 head=R:D021*3,C:D021,R:D020*3,C:D02 tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToMid()
    begin
        PickWidth(21, 3, 'D010');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=191 R=36 C=12 head=R:D021*3,C:D021,R:D020*3,C:D02 tail=:D011*3,C:D011,R:D010*3,C:D010');
        Observer.Expect('current', 'D010');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D010');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows21_ToMissing()
    begin
        PickWidth(21, 3, 'Z999');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=335 R=63 C=21 head=R:D021*3,C:D021,R:D020*3,C:D02 tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToFirst()
    begin
        PickWidth(62, 3, 'D062');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=302 R=44 C=1 head=R:D021,R:D022,R:D023,R:D024,R: tail=,R:D060,R:D061,R:D062*3,C:D062');
        Observer.Expect('current', 'D062');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D062');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToLast()
    begin
        PickWidth(62, 3, 'D001');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1278 R=227 C=62 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToMid()
    begin
        PickWidth(62, 3, 'D031');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=798 R=137 C=32 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D032*3,C:D032,R:D031*3,C:D031');
        Observer.Expect('current', 'D031');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D031');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows62_ToMissing()
    begin
        PickWidth(62, 3, 'Z999');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1278 R=227 C=62 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToFirst()
    begin
        PickWidth(80, 3, 'D080');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=428 R=62 C=1 head=R:D021,R:D022,R:D023,R:D024,R: tail=,R:D078,R:D079,R:D080*3,C:D080');
        Observer.Expect('current', 'D080');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D080');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToLast()
    begin
        PickWidth(80, 3, 'D001');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1692 R=299 C=80 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToMid()
    begin
        PickWidth(80, 3, 'D040');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1068 R=182 C=41 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D041*3,C:D041,R:D040*3,C:D040');
        Observer.Expect('current', 'D040');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D040');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows80_ToMissing()
    begin
        PickWidth(80, 3, 'Z999');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1692 R=299 C=80 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToFirst()
    begin
        PickWidth(99, 3, 'D099');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=561 R=81 C=1 head=R:D021,R:D022,R:D023,R:D024,R: tail=,R:D097,R:D098,R:D099*3,C:D099');
        Observer.Expect('current', 'D099');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D099');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToLast()
    begin
        PickWidth(99, 3, 'D001');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=2129 R=375 C=99 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToMid()
    begin
        PickWidth(99, 3, 'D049');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1361 R=231 C=51 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D050*3,C:D050,R:D049*3,C:D049');
        Observer.Expect('current', 'D049');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D049');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows99_ToMissing()
    begin
        PickWidth(99, 3, 'Z999');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=2129 R=375 C=99 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToFirst()
    begin
        PickWidth(100, 3, 'D100');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=568 R=82 C=1 head=R:D021,R:D022,R:D023,R:D024,R: tail=,R:D098,R:D099,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToLast()
    begin
        PickWidth(100, 3, 'D001');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=2152 R=379 C=100 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToMid()
    begin
        PickWidth(100, 3, 'D050');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1368 R=232 C=51 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D051*3,C:D051,R:D050*3,C:D050');
        Observer.Expect('current', 'D050');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D050');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_W3_Rows100_ToMissing()
    begin
        PickWidth(100, 3, 'Z999');
        Observer.Expect('opening log', 'R:D001,R:D002,R:D003,R:D004,R:D005,R:D006,R:D007,R:D008,R:D009,R:D010,R:D011,R:D012,R:D013,R:D014,R:D015,R:D016,R:D017,R:D018,R:D019,R:D020,R:D021,R:D001*3,C:D001');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=2152 R=379 C=100 head=R:D021,R:D022,R:D023,R:D024,R: tail=:D002*3,C:D002,R:D001*3,C:D001');
        Observer.Expect('current', 'D001');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D001');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToFirst()
    begin
        PickKind(1, 12, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D100,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=15 R=3 C=1 head=R:D100*3,C:D100 tail=R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToLast()
    begin
        PickKind(1, 12, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D100,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=169 R=36 C=12 head=R:D100*3,C:D100,R:D11*3,C:D11, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToMid()
    begin
        PickKind(1, 12, 'D06');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D100,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=99 R=21 C=7 head=R:D100*3,C:D100,R:D11*3,C:D11, tail=08,R:D07*3,C:D07,R:D06*3,C:D06');
        Observer.Expect('current', 'D06');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D06');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over12_ToMissing()
    begin
        PickKind(1, 12, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D100,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=169 R=36 C=12 head=R:D100*3,C:D100,R:D11*3,C:D11, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToFirst()
    begin
        PickKind(1, 30, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=69 R=12 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=27,R:D28,R:D29,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToLast()
    begin
        PickKind(1, 30, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=475 R=99 C=30 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToMid()
    begin
        PickKind(1, 30, 'D15');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=279 R=57 C=16 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=17,R:D16*3,C:D16,R:D15*3,C:D15');
        Observer.Expect('current', 'D15');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D15');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over30_ToMissing()
    begin
        PickKind(1, 30, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=475 R=99 C=30 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToFirst()
    begin
        PickKind(2, 12, 'D005');
        Observer.Expect('opening log', 'R:D012,R:D007,R:D002,R:D009,R:D004,R:D011,R:D006,R:D001,R:D008,R:D003,R:D010,R:D005,R:D012*3,C:D012');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=15 R=3 C=1 head=R:D005*3,C:D005 tail=R:D005*3,C:D005');
        Observer.Expect('current', 'D005');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D005');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToLast()
    begin
        PickKind(2, 12, 'D012');
        Observer.Expect('opening log', 'R:D012,R:D007,R:D002,R:D009,R:D004,R:D011,R:D006,R:D001,R:D008,R:D003,R:D010,R:D005,R:D012*3,C:D012');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=191 R=36 C=12 head=R:D005*3,C:D005,R:D010*3,C:D01 tail=:D007*3,C:D007,R:D012*3,C:D012');
        Observer.Expect('current', 'D012');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D012');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToMid()
    begin
        PickKind(2, 12, 'D006');
        Observer.Expect('opening log', 'R:D012,R:D007,R:D002,R:D009,R:D004,R:D011,R:D006,R:D001,R:D008,R:D003,R:D010,R:D005,R:D012*3,C:D012');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=95 R=18 C=6 head=R:D005*3,C:D005,R:D010*3,C:D01 tail=:D001*3,C:D001,R:D006*3,C:D006');
        Observer.Expect('current', 'D006');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D006');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr12_ToMissing()
    begin
        PickKind(2, 12, 'Z999');
        Observer.Expect('opening log', 'R:D012,R:D007,R:D002,R:D009,R:D004,R:D011,R:D006,R:D001,R:D008,R:D003,R:D010,R:D005,R:D012*3,C:D012');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=191 R=36 C=12 head=R:D005*3,C:D005,R:D010*3,C:D01 tail=:D007*3,C:D007,R:D012*3,C:D012');
        Observer.Expect('current', 'D012');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D012');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToFirst()
    begin
        PickKind(2, 30, 'D017');
        Observer.Expect('opening log', 'R:D030,R:D013,R:D026,R:D009,R:D022,R:D005,R:D018,R:D001,R:D014,R:D027,R:D010,R:D023,R:D006,R:D019,R:D002,R:D015,R:D028,R:D011,R:D024,R:D007,R:D020,R:D030*3,C:D030');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=78 R=12 C=1 head=R:D020,R:D003,R:D016,R:D029,R: tail=,R:D021,R:D004,R:D017*3,C:D017');
        Observer.Expect('current', 'D017');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D017');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToLast()
    begin
        PickKind(2, 30, 'D030');
        Observer.Expect('opening log', 'R:D030,R:D013,R:D026,R:D009,R:D022,R:D005,R:D018,R:D001,R:D014,R:D027,R:D010,R:D023,R:D006,R:D019,R:D002,R:D015,R:D028,R:D011,R:D024,R:D007,R:D020,R:D030*3,C:D030');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=542 R=99 C=30 head=R:D020,R:D003,R:D016,R:D029,R: tail=:D013*3,C:D013,R:D030*3,C:D030');
        Observer.Expect('current', 'D030');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D030');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToMid()
    begin
        PickKind(2, 30, 'D015');
        Observer.Expect('opening log', 'R:D030,R:D013,R:D026,R:D009,R:D022,R:D005,R:D018,R:D001,R:D014,R:D027,R:D010,R:D023,R:D006,R:D019,R:D002,R:D015,R:D028,R:D011,R:D024,R:D007,R:D020,R:D030*3,C:D030');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=302 R=54 C=15 head=R:D020,R:D003,R:D016,R:D029,R: tail=:D028*3,C:D028,R:D015*3,C:D015');
        Observer.Expect('current', 'D015');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D015');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr30_ToMissing()
    begin
        PickKind(2, 30, 'Z999');
        Observer.Expect('opening log', 'R:D030,R:D013,R:D026,R:D009,R:D022,R:D005,R:D018,R:D001,R:D014,R:D027,R:D010,R:D023,R:D006,R:D019,R:D002,R:D015,R:D028,R:D011,R:D024,R:D007,R:D020,R:D030*3,C:D030');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=542 R=99 C=30 head=R:D020,R:D003,R:D016,R:D029,R: tail=:D013*3,C:D013,R:D030*3,C:D030');
        Observer.Expect('current', 'D030');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D030');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToFirst()
    begin
        PickKind(1, 40, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=129 R=22 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=37,R:D38,R:D39,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToLast()
    begin
        PickKind(1, 40, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=675 R=139 C=40 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToMid()
    begin
        PickKind(1, 40, 'D20');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=409 R=82 C=21 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=22,R:D21*3,C:D21,R:D20*3,C:D20');
        Observer.Expect('current', 'D20');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D20');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over40_ToMissing()
    begin
        PickKind(1, 40, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=675 R=139 C=40 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToFirst()
    begin
        PickKind(1, 62, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=261 R=44 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=59,R:D60,R:D61,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToLast()
    begin
        PickKind(1, 62, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1115 R=227 C=62 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToMid()
    begin
        PickKind(1, 62, 'D31');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=695 R=137 C=32 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=33,R:D32*3,C:D32,R:D31*3,C:D31');
        Observer.Expect('current', 'D31');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D31');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over62_ToMissing()
    begin
        PickKind(1, 62, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1115 R=227 C=62 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToFirst()
    begin
        PickKind(1, 80, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=369 R=62 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=77,R:D78,R:D79,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToLast()
    begin
        PickKind(1, 80, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1475 R=299 C=80 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToMid()
    begin
        PickKind(1, 80, 'D40');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=929 R=182 C=41 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=42,R:D41*3,C:D41,R:D40*3,C:D40');
        Observer.Expect('current', 'D40');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D40');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over80_ToMissing()
    begin
        PickKind(1, 80, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1475 R=299 C=80 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToFirst()
    begin
        PickKind(1, 99, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=483 R=81 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=96,R:D97,R:D98,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToLast()
    begin
        PickKind(1, 99, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1855 R=375 C=99 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToMid()
    begin
        PickKind(1, 99, 'D49');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1183 R=231 C=51 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=51,R:D50*3,C:D50,R:D49*3,C:D49');
        Observer.Expect('current', 'D49');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D49');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over99_ToMissing()
    begin
        PickKind(1, 99, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1855 R=375 C=99 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over100_ToFirst()
    begin
        PickKind(1, 100, 'D100');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=489 R=82 C=1 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=97,R:D98,R:D99,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over100_ToLast()
    begin
        PickKind(1, 100, 'D01');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1875 R=379 C=100 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over100_ToMid()
    begin
        PickKind(1, 100, 'D50');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1189 R=232 C=51 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=52,R:D51*3,C:D51,R:D50*3,C:D50');
        Observer.Expect('current', 'D50');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D50');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Over100_ToMissing()
    begin
        PickKind(1, 100, 'Z999');
        Observer.Expect('opening log', 'R:D01,R:D02,R:D03,R:D04,R:D05,R:D06,R:D07,R:D08,R:D09,R:D10,R:D11,R:D12,R:D13,R:D14,R:D15,R:D16,R:D17,R:D18,R:D19,R:D20,R:D21,R:D01*3,C:D01');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1875 R=379 C=100 head=R:D21,R:D22,R:D23,R:D24,R:D25, tail=03,R:D02*3,C:D02,R:D01*3,C:D01');
        Observer.Expect('current', 'D01');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D01');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr62_ToFirst()
    begin
        PickKind(2, 62, 'D053');
        Observer.Expect('opening log', 'R:D062,R:D009,R:D018,R:D027,R:D036,R:D045,R:D054,R:D001,R:D010,R:D019,R:D028,R:D037,R:D046,R:D055,R:D002,R:D011,R:D020,R:D029,R:D038,R:D047,R:D056,R:D062*3,C:D062');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=302 R=44 C=1 head=R:D056,R:D003,R:D012,R:D021,R: tail=,R:D035,R:D044,R:D053*3,C:D053');
        Observer.Expect('current', 'D053');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D053');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr62_ToLast()
    begin
        PickKind(2, 62, 'D062');
        Observer.Expect('opening log', 'R:D062,R:D009,R:D018,R:D027,R:D036,R:D045,R:D054,R:D001,R:D010,R:D019,R:D028,R:D037,R:D046,R:D055,R:D002,R:D011,R:D020,R:D029,R:D038,R:D047,R:D056,R:D062*3,C:D062');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1278 R=227 C=62 head=R:D056,R:D003,R:D012,R:D021,R: tail=:D009*3,C:D009,R:D062*3,C:D062');
        Observer.Expect('current', 'D062');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D062');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr62_ToMid()
    begin
        PickKind(2, 62, 'D031');
        Observer.Expect('opening log', 'R:D062,R:D009,R:D018,R:D027,R:D036,R:D045,R:D054,R:D001,R:D010,R:D019,R:D028,R:D037,R:D046,R:D055,R:D002,R:D011,R:D020,R:D029,R:D038,R:D047,R:D056,R:D062*3,C:D062');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=782 R=134 C=31 head=R:D056,R:D003,R:D012,R:D021,R: tail=:D040*3,C:D040,R:D031*3,C:D031');
        Observer.Expect('current', 'D031');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D031');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr62_ToMissing()
    begin
        PickKind(2, 62, 'Z999');
        Observer.Expect('opening log', 'R:D062,R:D009,R:D018,R:D027,R:D036,R:D045,R:D054,R:D001,R:D010,R:D019,R:D028,R:D037,R:D046,R:D055,R:D002,R:D011,R:D020,R:D029,R:D038,R:D047,R:D056,R:D062*3,C:D062');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=1278 R=227 C=62 head=R:D056,R:D003,R:D012,R:D021,R: tail=:D009*3,C:D009,R:D062*3,C:D062');
        Observer.Expect('current', 'D062');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D062');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr99_ToFirst()
    begin
        PickKind(2, 99, 'D014');
        Observer.Expect('opening log', 'R:D099,R:D085,R:D071,R:D057,R:D043,R:D029,R:D015,R:D001,R:D086,R:D072,R:D058,R:D044,R:D030,R:D016,R:D002,R:D087,R:D073,R:D059,R:D045,R:D031,R:D017,R:D099*3,C:D099');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=561 R=81 C=1 head=R:D017,R:D003,R:D088,R:D074,R: tail=,R:D042,R:D028,R:D014*3,C:D014');
        Observer.Expect('current', 'D014');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D014');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr99_ToLast()
    begin
        PickKind(2, 99, 'D099');
        Observer.Expect('opening log', 'R:D099,R:D085,R:D071,R:D057,R:D043,R:D029,R:D015,R:D001,R:D086,R:D072,R:D058,R:D044,R:D030,R:D016,R:D002,R:D087,R:D073,R:D059,R:D045,R:D031,R:D017,R:D099*3,C:D099');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=2129 R=375 C=99 head=R:D017,R:D003,R:D088,R:D074,R: tail=:D085*3,C:D085,R:D099*3,C:D099');
        Observer.Expect('current', 'D099');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D099');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr99_ToMid()
    begin
        PickKind(2, 99, 'D049');
        Observer.Expect('opening log', 'R:D099,R:D085,R:D071,R:D057,R:D043,R:D029,R:D015,R:D001,R:D086,R:D072,R:D058,R:D044,R:D030,R:D016,R:D002,R:D087,R:D073,R:D059,R:D045,R:D031,R:D017,R:D099*3,C:D099');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1393 R=237 C=53 head=R:D017,R:D003,R:D088,R:D074,R: tail=:D035*3,C:D035,R:D049*3,C:D049');
        Observer.Expect('current', 'D049');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D049');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr99_ToMissing()
    begin
        PickKind(2, 99, 'Z999');
        Observer.Expect('opening log', 'R:D099,R:D085,R:D071,R:D057,R:D043,R:D029,R:D015,R:D001,R:D086,R:D072,R:D058,R:D044,R:D030,R:D016,R:D002,R:D087,R:D073,R:D059,R:D045,R:D031,R:D017,R:D099*3,C:D099');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=2129 R=375 C=99 head=R:D017,R:D003,R:D088,R:D074,R: tail=:D085*3,C:D085,R:D099*3,C:D099');
        Observer.Expect('current', 'D099');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D099');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr100_ToFirst()
    begin
        PickKind(2, 100, 'D057');
        Observer.Expect('opening log', 'R:D100,R:D043,R:D086,R:D029,R:D072,R:D015,R:D058,R:D001,R:D044,R:D087,R:D030,R:D073,R:D016,R:D059,R:D002,R:D045,R:D088,R:D031,R:D074,R:D017,R:D060,R:D100*3,C:D100');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=568 R=82 C=1 head=R:D060,R:D003,R:D046,R:D089,R: tail=,R:D071,R:D014,R:D057*3,C:D057');
        Observer.Expect('current', 'D057');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D057');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr100_ToLast()
    begin
        PickKind(2, 100, 'D100');
        Observer.Expect('opening log', 'R:D100,R:D043,R:D086,R:D029,R:D072,R:D015,R:D058,R:D001,R:D044,R:D087,R:D030,R:D073,R:D016,R:D059,R:D002,R:D045,R:D088,R:D031,R:D074,R:D017,R:D060,R:D100*3,C:D100');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=2152 R=379 C=100 head=R:D060,R:D003,R:D046,R:D089,R: tail=:D043*3,C:D043,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr100_ToMid()
    begin
        PickKind(2, 100, 'D050');
        Observer.Expect('opening log', 'R:D100,R:D043,R:D086,R:D029,R:D072,R:D015,R:D058,R:D001,R:D044,R:D087,R:D030,R:D073,R:D016,R:D059,R:D002,R:D045,R:D088,R:D031,R:D074,R:D017,R:D060,R:D100*3,C:D100');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1352 R=229 C=50 head=R:D060,R:D003,R:D046,R:D089,R: tail=:D093*3,C:D093,R:D050*3,C:D050');
        Observer.Expect('current', 'D050');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D050');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr100_ToMissing()
    begin
        PickKind(2, 100, 'Z999');
        Observer.Expect('opening log', 'R:D100,R:D043,R:D086,R:D029,R:D072,R:D015,R:D058,R:D001,R:D044,R:D087,R:D030,R:D073,R:D016,R:D059,R:D002,R:D045,R:D088,R:D031,R:D074,R:D017,R:D060,R:D100*3,C:D100');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=2152 R=379 C=100 head=R:D060,R:D003,R:D046,R:D089,R: tail=:D043*3,C:D043,R:D100*3,C:D100');
        Observer.Expect('current', 'D100');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D100');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr101_ToFirst()
    begin
        PickKind(2, 101, 'D072');
        Observer.Expect('opening log', 'R:D101,R:D029,R:D058,R:D087,R:D015,R:D044,R:D073,R:D001,R:D030,R:D059,R:D088,R:D016,R:D045,R:D074,R:D002,R:D031,R:D060,R:D089,R:D017,R:D046,R:D075,R:D101*3,C:D101');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=575 R=83 C=1 head=R:D075,R:D003,R:D032,R:D061,R: tail=,R:D014,R:D043,R:D072*3,C:D072');
        Observer.Expect('current', 'D072');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D072');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr101_ToLast()
    begin
        PickKind(2, 101, 'D101');
        Observer.Expect('opening log', 'R:D101,R:D029,R:D058,R:D087,R:D015,R:D044,R:D073,R:D001,R:D030,R:D059,R:D088,R:D016,R:D045,R:D074,R:D002,R:D031,R:D060,R:D089,R:D017,R:D046,R:D075,R:D101*3,C:D101');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=2175 R=383 C=101 head=R:D075,R:D003,R:D032,R:D061,R: tail=:D029*3,C:D029,R:D101*3,C:D101');
        Observer.Expect('current', 'D101');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D101');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr101_ToMid()
    begin
        PickKind(2, 101, 'D050');
        Observer.Expect('opening log', 'R:D101,R:D029,R:D058,R:D087,R:D015,R:D044,R:D073,R:D001,R:D030,R:D059,R:D088,R:D016,R:D045,R:D074,R:D002,R:D031,R:D060,R:D089,R:D017,R:D046,R:D075,R:D101*3,C:D101');
        Observer.Expect('GoToKey', 'Yes');
        Observer.Expect('GoToKey summary', 'len=1423 R=242 C=54 head=R:D075,R:D003,R:D032,R:D061,R: tail=:D079*3,C:D079,R:D050*3,C:D050');
        Observer.Expect('current', 'D050');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D050');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('SummaryHandler')]
    procedure RunModalGoToKey_Scr101_ToMissing()
    begin
        PickKind(2, 101, 'Z999');
        Observer.Expect('opening log', 'R:D101,R:D029,R:D058,R:D087,R:D015,R:D044,R:D073,R:D001,R:D030,R:D059,R:D088,R:D016,R:D045,R:D074,R:D002,R:D031,R:D060,R:D089,R:D017,R:D046,R:D075,R:D101*3,C:D101');
        Observer.Expect('GoToKey', 'No');
        Observer.Expect('GoToKey summary', 'len=2175 R=383 C=101 head=R:D075,R:D003,R:D032,R:D061,R: tail=:D029*3,C:D029,R:D101*3,C:D101');
        Observer.Expect('current', 'D101');
        Observer.Expect('RunModal', 'LookupOK');
        Observer.Expect('picked', 'D101');
        Observer.Verify();
    end;

    // The keys the seeding helper writes: Format(i, 2, '<Integer,2>...') of 99, 100 and 101, and what the 100 row table holds.
    [Test]
    procedure SeedKeys_Width2_Rows100()
    var
        Doc: Record "GTK Doc";
        Last: Record "GTK Doc";
    begin
        Observer.Observe('Format 9', Format(9, 2, '<Integer,2><Filler Character,0>'));
        Observer.Observe('Format 99', Format(99, 2, '<Integer,2><Filler Character,0>'));
        Observer.Observe('Format 100', Format(100, 2, '<Integer,2><Filler Character,0>'));
        Observer.Observe('Format 101', Format(101, 2, '<Integer,2><Filler Character,0>'));
        Observer.Observe('Format 100 width 3', Format(100, 3, '<Integer,3><Filler Character,0>'));
        Observer.Observe('Format 100 picture only', Format(100, 0, '<Integer,2><Filler Character,0>'));
        Seed(100);
        Observer.Observe('Count', Format(Doc.Count()));
        Doc.FindFirst();
        Observer.Observe('first key', Doc."No.");
        Doc.FindLast();
        Observer.Observe('last key', Doc."No.");
        Last.SetRange("Posting Date", 20260101D + 100);
        Last.FindFirst();
        Observer.Observe('key of highest date', Last."No.");
        Observer.Observe('Get D100', Format(Doc.Get('D100')));
        Observer.Expect('Format 9', '09');
        Observer.Expect('Format 99', '99');
        Observer.Expect('Format 100', '**');
        Observer.Expect('Format 101', '**');
        Observer.Expect('Format 100 width 3', '100');
        Observer.Expect('Format 100 picture only', '**');
        Observer.Expect('Count', '100');
        Observer.Expect('first key', 'D**');
        Observer.Expect('last key', 'D99');
        Observer.Expect('key of highest date', 'D**');
        Observer.Expect('Get D100', 'No');
        Observer.Verify();
    end;
}
