// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods/devenv-passing-parameters
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); own objects 97400..97409 (LT SPNB Header, REC BVPage Row, REC BVPage Log,
//   REC BVPage Callee, LT SPNB Header Card, REC BVPage Row Card Part, REC BVPage Row List Part, REC BVPage Row List,
//   REC BVPage Journal, REC BVPage Tests)
// local object: the pages (a CardPart and a ListPart linked by SubPageLink, a List, a Worksheet with a filter group 2 filter set in
//   OnOpenPage) and their own procedures and triggers that hand Rec by value are what is under test; the table's procedure is the
//   Row.Proc(Row) callee, and its key ByKind gives the pages a declared secondary key.
// Probe (follow-up of corpus pull request 1638 and of ByValueRecordViewListPart.al; AL Runner issue 8596, shapes 1 and 3): the view a
//   by-value record parameter holds when
//   - shape 1: a page's own local procedure is the callee: a CardPart's OnAfterGetRecord or OnOpenPage hands Rec (which holds the
//     host's SubPageLink filter in filter group 4) to a local procedure of the part; the same through a local IntegrationEvent of
//     the part raised with the by-value copy; a ListPart's page field OnValidate hands Rec to its own local procedure; a List opened
//     by Page.Run(page, Rec) with a declared secondary key and a group 0 filter; the host opened by SetTableView, SetRecord and
//     RunModal; and the CardPart's OnAfterGetRecord or OnOpenPage calling a local procedure with no arguments, which hands Rec to
//     the local procedure (the Base Application factbox's CalcNoOfRecords shape; the two ViaPageProc tests);
//   - shape 3: Row.Proc(Row) (Rec.Describe(Rec)) is called from a Worksheet page's OnAfterGetCurrRecord while Rec holds a filter in
//     filter group 2 set by OnOpenPage: on a stored row, on a new line (DelayedInsert; the trigger's last run from New() through a
//     SetValue), with the filter in group 0, from
//     an OnAction trigger, through a procedure of the page, and (control) handing Rec to a codeunit procedure; and (review of corpus
//     pull request 1691) Rec.DescribeTwo(Rec, 7), a table procedure with a second parameter, and the group 2 filter on the second
//     primary key field ("Line No." = 10000) with Rec.Describe(Rec);
//   - a temporary record with an ad hoc key (SetCurrentKey on a field no key declares) handed by value to a parameter that is not
//     declared temporary; and the same with a SetRange on the temporary record first, on the primary key's Line No., on its Head
//     No. (the review of AL Runner pull request 9683) and on the ad hoc key's field Note, which no key declares (al-runner issue 9662).
//   Readings in the callee, as in ByValueRecordViewListPart.al: its filter group, key and order, its filters per filter group (-1 to
//   6), Count, the fields it holds, Find() and the fields it reads then. Shape 1 adds seq: SetCurrentKey on the primary key,
//   SetRange("Line No.", 20000), FindFirst, Mark(true), SetRange("Line No."), MarkedOnly(true), Count. Shape 3 adds other: a local
//   record that Copy()s the parameter and then SetRange(Kind, 'K1'): its filter group, filters per group and Count. The caller's
//   readings right after the call: its filter group, filters per group and Count. Each reading is logged in a slot of the
//   SingleInstance log (the last call wins), so a trigger that runs more than once logs its last run.
//   Measured on a local BC 29.0.54011.57673 (Linux, W1, en-US session). The first seventeen tests: CI on 27.5 gave the same readings,
//   both 27.5 legs alike, so they hold on every version with no version guard. The two review cells of corpus pull request 1691: CI
//   on 27.5 gave the same readings too. ByValue_TemporaryAdHocKeyHeadNoFilter_ToStoredParameter: CI on 27.5 gave the same readings
//   too.
// BC versions: 27, 28, 29 by CI

table 97401 "REC BVPage Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[10]) { }
        field(2; "Line No."; Integer) { }
        field(3; Amount; Decimal) { }
        field(4; Note; Text[30]) { }
        field(5; Kind; Code[10]) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
        key(ByKind; Kind, "Line No.") { }
    }

    // Row.Proc(Row): the parameter is a by-value copy of the receiver's record.
    procedure Describe(Copy: Record "REC BVPage Row"): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Result: Text;
    begin
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' other=' + Callee.CopyThenSetRange(Copy));
    end;

    // Rec.Proc(Rec, X): the same hand-off to a procedure with a second parameter.
    procedure DescribeTwo(Copy: Record "REC BVPage Row"; Tag: Integer): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Result: Text;
    begin
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' other=' + Callee.CopyThenSetRange(Copy) + ' tag=' + Format(Tag));
    end;

    // The filter on the second primary key field instead of the first.
    procedure SelectLine(Group: Integer)
    begin
        FilterGroup(Group);
        SetRange("Line No.", 10000);
        FilterGroup(0);
    end;

    procedure SelectBatch(Group: Integer)
    begin
        FilterGroup(Group);
        SetRange("Head No.", 'H1');
        FilterGroup(0);
    end;

    procedure CallerView(): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Saved: Integer;
        Group: Integer;
        Result: Text;
    begin
        Saved := FilterGroup();
        Result := 'grp=' + Format(Saved);
        foreach Group in Callee.GroupNos() do begin
            FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + GetFilters() + '}';
        end;
        FilterGroup(Saved);
        exit(Result + ' n=' + Format(Count()));
    end;
}

// The readings of the triggers, by slot; the last call wins. Mode and Group steer the pages' triggers.
codeunit 97402 "REC BVPage Log"
{
    SingleInstance = true;

    var
        Slots: Dictionary of [Text, Text];
        Armed: Boolean;
        Mode: Integer;
        Group: Integer;

    procedure Reset()
    begin
        Clear(Slots);
        Armed := false;
        Mode := 0;
        Group := 2;
    end;

    procedure Arm(NewMode: Integer; NewGroup: Integer)
    begin
        Clear(Slots);
        Armed := true;
        Mode := NewMode;
        Group := NewGroup;
    end;

    procedure IsArmed(): Boolean
    begin
        exit(Armed);
    end;

    procedure GetMode(): Integer
    begin
        exit(Mode);
    end;

    procedure GetGroup(): Integer
    begin
        exit(Group);
    end;

    procedure SetSlot(Slot: Text; Entry: Text)
    begin
        if Armed then
            Slots.Set(Slot, Entry);
    end;

    procedure GetSlot(Slot: Text): Text
    var
        Entry: Text;
    begin
        if Slots.Get(Slot, Entry) then
            exit(Entry);
        exit('(not logged)');
    end;

    procedure ClearSlots()
    begin
        Clear(Slots);
    end;
}

codeunit 97403 "REC BVPage Callee"
{
    procedure Describe(R: Record "REC BVPage Row"): Text
    begin
        exit(DescribeCopy(R));
    end;

    // The record is a by-value parameter, passed on as var so it is not copied again.
    procedure DescribeCopy(var R: Record "REC BVPage Row"): Text
    var
        Group: Integer;
        Result: Text;
    begin
        Result := 'grp=' + Format(R.FilterGroup()) + ' key=' + R.CurrentKey() + ' asc=' + Format(R.Ascending());
        foreach Group in GroupNos() do begin
            R.FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + R.GetFilters() + '}';
        end;
        R.FilterGroup(0);
        Result += ' n=' + Format(R.Count()) + ' holds=' + Fields(R);
        if R.Find() then
            Result += ' find=Yes reads=' + Fields(R)
        else
            Result += ' find=No';
        exit(Result);
    end;

    // The sequence of the Base Application factbox on the copy: a key, a filter, a mark, MarkedOnly, Count.
    procedure Seq(var R: Record "REC BVPage Row"): Text
    begin
        R.SetCurrentKey("Head No.", "Line No.");
        R.SetRange("Line No.", 20000);
        if R.FindFirst() then
            R.Mark(true);
        R.SetRange("Line No.");
        R.MarkedOnly(true);
        exit('seq_n=' + Format(R.Count()));
    end;

    procedure CopyThenSetRange(var R: Record "REC BVPage Row"): Text
    var
        Other: Record "REC BVPage Row";
        Group: Integer;
        Result: Text;
    begin
        Other.Copy(R);
        Other.SetRange(Kind, 'K1');
        Result := 'grp=' + Format(Other.FilterGroup());
        foreach Group in GroupNos() do begin
            Other.FilterGroup(Group);
            Result += ' ' + Format(Group) + '={' + Other.GetFilters() + '}';
        end;
        Other.FilterGroup(0);
        exit(Result + ' n=' + Format(Other.Count()));
    end;

    // A temporary record with an ad hoc key, handed by value to a parameter that is not declared temporary.
    procedure AdHoc(R: Record "REC BVPage Row"): Text
    var
        Order: Text;
    begin
        if R.FindSet() then
            repeat
                Order += R."Head No." + '/' + Format(R."Line No.") + ' ';
            until R.Next() = 0;
        exit('temp=' + Format(R.IsTemporary()) + ' key=' + R.CurrentKey() + ' view=' + R.GetView() + ' order=' + Order.TrimEnd());
    end;

    // As AdHoc, with the filters the parameter holds (al-runner issue 9662: whether the caller's filters carry over).
    procedure AdHocFiltered(R: Record "REC BVPage Row"): Text
    var
        Order: Text;
    begin
        if R.FindSet() then
            repeat
                Order += R."Head No." + '/' + Format(R."Line No.") + ' ';
            until R.Next() = 0;
        exit('temp=' + Format(R.IsTemporary()) + ' key=' + R.CurrentKey() + ' filters={' + R.GetFilters() + '} view=' + R.GetView() +
            ' order=' + Order.TrimEnd());
    end;

    procedure Fields(R: Record "REC BVPage Row"): Text
    begin
        exit(R."Head No." + '/' + Format(R."Line No.") + ' amount=' + Format(R.Amount, 0, 9) + ' note=' + R.Note + ' kind=' + R.Kind);
    end;

    procedure GroupNos(): List of [Integer]
    var
        Groups: List of [Integer];
        Group: Integer;
    begin
        for Group := -1 to 6 do
            Groups.Add(Group);
        exit(Groups);
    end;

    [EventSubscriber(ObjectType::Page, Page::"REC BVPage Row Card Part", 'OnOwnLocal', '', false, false)]
    local procedure LogOwnLocalEvent(Copy: Record "REC BVPage Row")
    var
        Log: Codeunit "REC BVPage Log";
    begin
        Log.SetSlot('event', DescribeCopy(Copy));
    end;
}

page 97404 "REC BVPage Head Card"
{
    PageType = Document;
    SourceTable = "LT SPNB Header";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { ApplicationArea = All; }
            part(CardPart; "REC BVPage Row Card Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
            part(ListPart; "REC BVPage Row List Part")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
            }
        }
    }
}

page 97405 "REC BVPage Row Card Part"
{
    PageType = CardPart;
    SourceTable = "REC BVPage Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            field(Amount; Rec.Amount) { ApplicationArea = All; }
        }
    }

    // Mode 5: the trigger calls a local procedure with no arguments, which hands Rec to OwnLocal (the Base Application factbox's
    // CalcNoOfRecords shape).
    trigger OnOpenPage()
    var
        Log: Codeunit "REC BVPage Log";
    begin
        if Log.GetMode() = 5 then
            Log.SetSlot('open_via', 'callee ' + ViaPageProc() + ';caller ' + Rec.CallerView())
        else
            Log.SetSlot('open', 'callee ' + OwnLocal(Rec) + ';caller ' + Rec.CallerView());
    end;

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "REC BVPage Log";
    begin
        if Log.GetMode() = 5 then
            Log.SetSlot('part_via', 'callee ' + ViaPageProc() + ';caller ' + Rec.CallerView())
        else
            Log.SetSlot('part', 'callee ' + OwnLocal(Rec) + ';caller ' + Rec.CallerView());
    end;

    local procedure ViaPageProc(): Text
    begin
        exit(OwnLocal(Rec));
    end;

    // The page's own procedure is the callee; mode 4 raises the part's local event with the copy first.
    local procedure OwnLocal(Copy: Record "REC BVPage Row"): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Log: Codeunit "REC BVPage Log";
        Result: Text;
    begin
        if Log.IsArmed() and (Log.GetMode() = 4) then
            OnOwnLocal(Copy);
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' ' + Callee.Seq(Copy));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnOwnLocal(Copy: Record "REC BVPage Row")
    begin
    end;
}

page 97406 "REC BVPage Row List Part"
{
    PageType = ListPart;
    SourceTable = "REC BVPage Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; Editable = false; }
                field(Note; Rec.Note)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "REC BVPage Log";
                    begin
                        Log.SetSlot('listpart', 'callee ' + OwnLocal(Rec) + ';caller ' + Rec.CallerView());
                    end;
                }
            }
        }
    }

    local procedure OwnLocal(Copy: Record "REC BVPage Row"): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Result: Text;
    begin
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' ' + Callee.Seq(Copy));
    end;
}

page 97407 "REC BVPage Row List"
{
    PageType = List;
    SourceTable = "REC BVPage Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.") { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "REC BVPage Log";
    begin
        Log.SetSlot('list', 'callee ' + OwnLocal(Rec) + ';caller ' + Rec.CallerView());
        Log.SetSlot('list obsolete', 'callee ' + OwnLocalObsolete(Rec) + ';caller ' + Rec.CallerView());
    end;

    local procedure OwnLocal(Copy: Record "REC BVPage Row"): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Result: Text;
    begin
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' ' + Callee.Seq(Copy));
    end;

    [Obsolete('The attribute is under test.', '1.0')]
    local procedure OwnLocalObsolete(Copy: Record "REC BVPage Row"): Text
    var
        Callee: Codeunit "REC BVPage Callee";
        Result: Text;
    begin
        Result := Callee.DescribeCopy(Copy);
        exit(Result + ' ' + Callee.Seq(Copy));
    end;
}

page 97408 "REC BVPage Journal"
{
    PageType = Worksheet;
    SourceTable = "REC BVPage Row";
    ApplicationArea = All;
    UsageCategory = None;
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(DescribeAction)
            {
                ApplicationArea = All;
                Caption = 'Describe';

                trigger OnAction()
                var
                    Log: Codeunit "REC BVPage Log";
                begin
                    Log.SetSlot('action', 'callee ' + Rec.Describe(Rec) + ';caller ' + Rec.CallerView());
                end;
            }
        }
    }

    trigger OnOpenPage()
    var
        Log: Codeunit "REC BVPage Log";
    begin
        if Log.GetMode() = 8 then
            Rec.SelectLine(Log.GetGroup())
        else
            Rec.SelectBatch(Log.GetGroup());
    end;

    // Mode 0: Rec.Describe(Rec); mode 1: through a procedure of the page; mode 2 (control): a codeunit procedure; mode 7:
    // Rec.DescribeTwo(Rec, 7); mode 8: Rec.Describe(Rec) with the filter on "Line No." (OnOpenPage).
    trigger OnAfterGetCurrRecord()
    var
        Callee: Codeunit "REC BVPage Callee";
        Log: Codeunit "REC BVPage Log";
    begin
        case Log.GetMode() of
            0:
                Log.SetSlot('journal', 'callee ' + Rec.Describe(Rec) + ';caller ' + Rec.CallerView());
            1:
                Log.SetSlot('journal', 'callee ' + DescribeViaPage() + ';caller ' + Rec.CallerView());
            2:
                Log.SetSlot('journal', 'callee ' + Callee.Describe(Rec) + ';caller ' + Rec.CallerView());
            7:
                Log.SetSlot('journal', 'callee ' + Rec.DescribeTwo(Rec, 7) + ';caller ' + Rec.CallerView());
            8:
                Log.SetSlot('journal', 'callee ' + Rec.Describe(Rec) + ';caller ' + Rec.CallerView());
        end;
    end;

    local procedure DescribeViaPage(): Text
    begin
        exit(Rec.Describe(Rec));
    end;
}

codeunit 97409 "REC BVPage Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "REC BVPage Log";

    local procedure Initialize()
    var
        Head: Record "LT SPNB Header";
        Row: Record "REC BVPage Row";
    begin
        Log.Reset();
        Head.DeleteAll();
        Row.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Head."No." := 'H2';
        Head.Insert();
        AddRow('H1', 10000, 5, 'K2');
        AddRow('H1', 20000, 1, 'K1');
        AddRow('H2', 10000, 3, 'K1');
    end;

    local procedure AddRow(HeadNo: Code[10]; LineNo: Integer; Amount: Decimal; Kind: Code[10])
    var
        Row: Record "REC BVPage Row";
    begin
        Row."Head No." := HeadNo;
        Row."Line No." := LineNo;
        Row.Amount := Amount;
        Row.Note := 'old';
        Row.Kind := Kind;
        Row.Insert();
    end;

    local procedure OpenHostOnH1(var HeadCard: TestPage "REC BVPage Head Card")
    var
        Head: Record "LT SPNB Header";
    begin
        Head.Get('H1');
        HeadCard.OpenEdit();
        HeadCard.GoToRecord(Head);
    end;

    // Shape 1: a page's own local procedure as the callee.
    [Test]
    procedure ByValue_CardPartLink_OwnLocalProc_FromOnAfterGetRecord()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
    begin
        Initialize();
        Log.Arm(0, 2);
        OpenHostOnH1(HeadCard);
        Observer.Observe('part', Log.GetSlot('part'));
        HeadCard.Close();
        Observer.Expect('part', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={Head No.: H1} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CardPartLink_OwnLocalProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
    begin
        Initialize();
        Log.Arm(0, 2);
        OpenHostOnH1(HeadCard);
        Observer.Observe('open', Log.GetSlot('open'));
        HeadCard.Close();
        Observer.Expect('open', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=/0 amount=0 note= kind= find=No seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_ListPartLink_PageFieldOnValidate_OwnLocalProc()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
        Row: Record "REC BVPage Row";
    begin
        Initialize();
        OpenHostOnH1(HeadCard);
        Row.Get('H1', 10000);
        HeadCard.ListPart.GoToRecord(Row);
        Log.Arm(0, 2);
        HeadCard.ListPart.Note.SetValue('new');
        Observer.Observe('listpart', Log.GetSlot('listpart'));
        HeadCard.Close();
        Observer.Expect('listpart', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=new kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={Head No.: H1} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CardPartLink_OwnLocalProc_ThenEvent()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
    begin
        Initialize();
        Log.Arm(4, 2);
        OpenHostOnH1(HeadCard);
        Observer.Observe('event', Log.GetSlot('event'));
        HeadCard.Close();
        Observer.Expect('event', 'grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageRec_Group0_OwnLocalProc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC BVPage Row";
        List: TestPage "REC BVPage Row List";
    begin
        Initialize();
        Row.SetCurrentKey(Kind, "Line No.");
        Row.SetRange("Head No.", 'H1');
        Log.Arm(0, 2);
        List.Trap();
        Page.Run(Page::"REC BVPage Row List", Row);
        Observer.Observe('list', Log.GetSlot('list'));
        List.Close();
        Observer.Expect('list', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/20000 amount=1 note=old kind=K1 find=Yes reads=H1/20000 amount=1 note=old kind=K1 seq_n=1;caller grp=0 -1={} 0={Head No.: H1} 1={} 2={} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('HostModalOk')]
    procedure ByValue_HostRunModal_SetTableView_CardPart()
    var
        Observer: Codeunit "Probe Observer";
        Head: Record "LT SPNB Header";
        HostPage: Page "REC BVPage Head Card";
    begin
        Initialize();
        Head.SetRange("No.", 'H1');
        Head.FindFirst();
        Log.Arm(0, 2);
        HostPage.SetTableView(Head);
        HostPage.SetRecord(Head);
        HostPage.RunModal();
        Observer.Observe('part', Log.GetSlot('part'));
        Observer.Expect('part', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={Head No.: H1} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure HostModalOk(var HeadCard: TestPage "REC BVPage Head Card")
    begin
        HeadCard.OK().Invoke();
    end;

    // Shape 3: Row.Proc(Row) from a page trigger while Rec holds a filter in filter group 2.
    [Test]
    procedure ByValue_PageTrigger_RowProcRow_Group2_StoredRow()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(0, 2);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageTrigger_RowProcRow_Group2_NewLineSetValue()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(0, 2);
        Jnl.OpenEdit();
        Log.ClearSlots();
        Jnl.New();
        Jnl.Amount.SetValue(7);
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/0 amount=0 note= kind= find=No other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageTrigger_RowProcRow_Group0()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(0, 0);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={Head No.: H1} 1={} 2={} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageAction_RowProcRow_Group2()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(3, 2);
        Jnl.OpenEdit();
        Jnl.DescribeAction.Invoke();
        Observer.Observe('action', Log.GetSlot('action'));
        Jnl.Close();
        Observer.Expect('action', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageTrigger_ProcNoReceiver_Group2()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(1, 2);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageTrigger_Codeunit_Group2()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(2, 2);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    // A temporary record with an ad hoc key handed by value to a parameter that is not declared temporary. The temporary record
    // holds T/1 (note c), T/2 (a) and T/3 (b); the database table holds the rows of Initialize.
    [Test]
    procedure ByValue_TemporaryAdHocKey_ToStoredParameter()
    var
        Observer: Codeunit "Probe Observer";
        Callee: Codeunit "REC BVPage Callee";
        Temp: Record "REC BVPage Row" temporary;
    begin
        Initialize();
        AddTemp(Temp, 1, 'c');
        AddTemp(Temp, 2, 'a');
        AddTemp(Temp, 3, 'b');
        Temp.SetCurrentKey(Note);
        Temp.FindFirst();
        Observer.Observe('caller', 'key=' + Temp.CurrentKey() + ' view=' + Temp.GetView());
        Observer.Observe('param', Callee.AdHoc(Temp));
        Observer.Expect('caller', 'key=Note view=VERSION(1) SORTING(Note)');
        Observer.Expect('param', 'temp=No key=Head No.,Line No. view=VERSION(1) SORTING(Head No.,Line No.) order=H1/10000 H1/20000 H2/10000');
        Observer.Verify();
    end;

    local procedure AddTemp(var Temp: Record "REC BVPage Row" temporary; LineNo: Integer; Note: Text[30])
    begin
        Temp.Init();
        Temp."Head No." := 'T';
        Temp."Line No." := LineNo;
        Temp.Note := Note;
        Temp.Insert();
    end;

    // The by-value caller is a page procedure with no arguments, called from the CardPart's trigger (follow-up review of #1691).
    [Test]
    procedure ByValue_CardPartLink_OwnLocalProc_ViaPageProc()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
    begin
        Initialize();
        Log.Arm(5, 2);
        OpenHostOnH1(HeadCard);
        Observer.Observe('part_via', Log.GetSlot('part_via'));
        HeadCard.Close();
        Observer.Expect('part_via', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={Head No.: H1} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_CardPartLink_OwnLocalProc_ViaPageProc_FromOnOpenPage()
    var
        Observer: Codeunit "Probe Observer";
        HeadCard: TestPage "REC BVPage Head Card";
    begin
        Initialize();
        Log.Arm(5, 2);
        OpenHostOnH1(HeadCard);
        Observer.Observe('open_via', Log.GetSlot('open_via'));
        HeadCard.Close();
        Observer.Expect('open_via', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=/0 amount=0 note= kind= find=No seq_n=1;caller grp=0 -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3');
        Observer.Verify();
    end;

    // As ByValue_TemporaryAdHocKey_ToStoredParameter, with a SetRange on the temporary record first (al-runner issue 9662).
    [Test]
    procedure ByValue_TemporaryAdHocKeyFiltered_ToStoredParameter()
    var
        Observer: Codeunit "Probe Observer";
        Callee: Codeunit "REC BVPage Callee";
        Temp: Record "REC BVPage Row" temporary;
    begin
        Initialize();
        AddTemp(Temp, 1, 'c');
        AddTemp(Temp, 2, 'a');
        AddTemp(Temp, 3, 'b');
        Temp.SetCurrentKey(Note);
        Temp.SetRange("Line No.", 2, 3);
        Temp.FindFirst();
        Observer.Observe('caller', 'key=' + Temp.CurrentKey() + ' filters={' + Temp.GetFilters() + '} view=' + Temp.GetView());
        Observer.Observe('param', Callee.AdHocFiltered(Temp));
        Observer.Expect('caller', 'key=Note filters={Line No.: 2..3} view=VERSION(1) SORTING(Note) WHERE(Line No.=FILTER(2..3))');
        Observer.Expect('param', 'temp=No key=Head No.,Line No. filters={} view=VERSION(1) SORTING(Head No.,Line No.) order=H1/10000 H1/20000 H2/10000');
        Observer.Verify();
    end;

    // As ByValue_TemporaryAdHocKeyFiltered_ToStoredParameter, with the one filter on a field no key declares, SetRange(Note, 'a')
    // (only the temporary row T/2 holds 'a'; the database rows hold 'old').
    [Test]
    procedure ByValue_TemporaryAdHocKeyNonKeyFilter_ToStoredParameter()
    var
        Observer: Codeunit "Probe Observer";
        Callee: Codeunit "REC BVPage Callee";
        Temp: Record "REC BVPage Row" temporary;
    begin
        Initialize();
        AddTemp(Temp, 1, 'c');
        AddTemp(Temp, 2, 'a');
        AddTemp(Temp, 3, 'b');
        Temp.SetCurrentKey(Note);
        Temp.SetRange(Note, 'a');
        Temp.FindFirst();
        Observer.Observe('caller', 'key=' + Temp.CurrentKey() + ' filters={' + Temp.GetFilters() + '} view=' + Temp.GetView());
        Observer.Observe('param', Callee.AdHocFiltered(Temp));
        Observer.Expect('caller', 'key=Note filters={Note: a} view=VERSION(1) SORTING(Note) WHERE(Note=FILTER(a))');
        Observer.Expect('param', 'temp=No key=Head No.,Line No. filters={} view=VERSION(1) SORTING(Head No.,Line No.) order=H1/10000 H1/20000 H2/10000');
        Observer.Verify();
    end;

    // Review of corpus pull request 1691 (AL Runner pull request 9683): Rec.Proc(Rec, X) with a second parameter, and the group 2
    // filter on the second primary key field.
    [Test]
    procedure ByValue_PageTrigger_RowProcRowTwoParams_Group2()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(7, 2);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2 tag=7;caller grp=0 -1={} 0={} 1={} 2={Head No.: H1} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    [Test]
    procedure ByValue_PageTrigger_RowProcRow_Group2_SecondKeyField()
    var
        Observer: Codeunit "Probe Observer";
        Jnl: TestPage "REC BVPage Journal";
    begin
        Initialize();
        Log.Arm(8, 2);
        Jnl.OpenEdit();
        Observer.Observe('journal', Log.GetSlot('journal'));
        Jnl.Close();
        Observer.Expect('journal', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/10000 amount=5 note=old kind=K2 find=Yes reads=H1/10000 amount=5 note=old kind=K2 other=grp=0 -1={} 0={Kind: K1} 1={} 2={} 3={} 4={} 5={} 6={} n=2;caller grp=0 -1={} 0={} 1={} 2={Line No.: 10000} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;

    // As ByValue_TemporaryAdHocKeyFiltered_ToStoredParameter, with the filter on the first primary key field instead:
    // SetRange("Head No.", 'T'), the value every temporary row holds (review of AL Runner pull request 9683).
    [Test]
    procedure ByValue_TemporaryAdHocKeyHeadNoFilter_ToStoredParameter()
    var
        Observer: Codeunit "Probe Observer";
        Callee: Codeunit "REC BVPage Callee";
        Temp: Record "REC BVPage Row" temporary;
    begin
        Initialize();
        AddTemp(Temp, 1, 'c');
        AddTemp(Temp, 2, 'a');
        AddTemp(Temp, 3, 'b');
        Temp.SetCurrentKey(Note);
        Temp.SetRange("Head No.", 'T');
        Temp.FindFirst();
        Observer.Observe('caller', 'key=' + Temp.CurrentKey() + ' filters={' + Temp.GetFilters() + '} view=' + Temp.GetView());
        Observer.Observe('param', Callee.AdHocFiltered(Temp));
        Observer.Expect('caller', 'key=Note filters={Head No.: T} view=VERSION(1) SORTING(Note) WHERE(Head No.=FILTER(T))');
        Observer.Expect('param', 'temp=No key=Head No.,Line No. filters={} view=VERSION(1) SORTING(Head No.,Line No.) order=H1/10000 H1/20000 H2/10000');
        Observer.Verify();
    end;

    // Added (al-runner issue 10765): the local procedure has the attribute Obsolete (observed on a local BC 28.5).
    [Test]
    procedure ByValue_PageRec_Group0_ObsoleteOwnLocalProc()
    var
        Observer: Codeunit "Probe Observer";
        Row: Record "REC BVPage Row";
        List: TestPage "REC BVPage Row List";
    begin
        Initialize();
        Row.SetCurrentKey(Kind, "Line No.");
        Row.SetRange("Head No.", 'H1');
        Log.Arm(0, 2);
        List.Trap();
        Page.Run(Page::"REC BVPage Row List", Row);
        Observer.Observe('list', Log.GetSlot('list obsolete'));
        List.Close();
        Observer.Expect('list', 'callee grp=0 key=Head No.,Line No. asc=Yes -1={} 0={} 1={} 2={} 3={} 4={} 5={} 6={} n=3 holds=H1/20000 amount=1 note=old kind=K1 find=Yes reads=H1/20000 amount=1 note=old kind=K1 seq_n=1;caller grp=0 -1={} 0={Head No.: H1} 1={} 2={} 3={} 4={} 5={} 6={} n=2');
        Observer.Verify();
    end;
}
