// Probe writer-c: table globals (ADR-021) open points. Observe-only: every test records values via "Probe Observer".
// Settles docs/probes-needed.md "Table globals (ADR-021)" rows: xRec in a plain procedure, Rename, records in arrays,
// SetTable target, Clear/Reset of record/collection globals, Page Insert/Modify without a validation.
// Fixtures: self-contained table 69700, 69701, page 69702, codeunit 69703.

table 69700 "PW TG Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Txt; Text[30]) { }
        field(3; Amount; Decimal) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    var
        Counter: Integer;
        Tag: Text[30];
        Flag: Boolean;
        Dec: Decimal;
        Names: List of [Text];
        Dict: Dictionary of [Text, Integer];
        Inner: Record "PW TG Row";
        Opt: Option A,B,C;

    trigger OnInsert()
    begin
        LogLine('OnInsert ' + Describe());
    end;

    trigger OnModify()
    begin
        LogLine('OnModify ' + Describe() + ' xRec.Txt=' + xRec.Txt + ' xRec.' + xRec.Describe());
    end;

    trigger OnRename()
    begin
        LogLine('OnRename ' + Describe() + ' xRec.Id=' + xRec.Id + ' xRec.' + xRec.Describe());
    end;

    procedure LogLine(T: Text)
    var
        LogRec: Record "PW TG Log";
    begin
        LogRec.Init();
        LogRec.Line := CopyStr(T, 1, MaxStrLen(LogRec.Line));
        LogRec.Insert();
    end;

    procedure SetCounter(N: Integer)
    begin
        Counter := N;
    end;

    procedure SetAll()
    begin
        Counter := 7;
        Tag := 'tag';
        Flag := true;
        Dec := 1.5;
        Names.Add('n1');
        Names.Add('n2');
        Dict.Add('k', 1);
        Inner.Txt := 'inner';
        Opt := Opt::C;
    end;

    procedure Describe(): Text
    begin
        exit(StrSubstNo('globals[C=%1 T=%2 F=%3 D=%4 L=%5 Dict=%6 Inner=%7 Opt=%8]', Counter, Tag, Flag, Dec, Names.Count(), Dict.Count(), Inner.Txt, Opt));
    end;

    procedure XRecInfo(): Text
    begin
        exit('xRec.Id=' + xRec.Id + ' xRec.Txt=' + xRec.Txt + ' xRec.' + xRec.Describe());
    end;

    procedure SetXRecCounter(N: Integer)
    begin
        xRec.SetCounter(N);
    end;
}

table 69701 "PW TG Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

page 69702 "PW TG Card"
{
    PageType = Card;
    SourceTable = "PW TG Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Txt; Rec.Txt) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ChangeInRec)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Rec.Txt := 'by action';
                    Rec.SetCounter(7);
                end;
            }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 'PGNEW';
        Rec.SetCounter(9);
    end;
}

codeunit 69703 "PW Table Globals Probe"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure Initialize()
    var
        Row: Record "PW TG Row";
        LogRec: Record "PW TG Log";
    begin
        Row.DeleteAll(false);
        LogRec.DeleteAll(false);
    end;

    [Test]
    procedure XRecPlainProc_NewVariable()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Observer.Observe('xrec_new_variable', Row.XRecInfo());
        Observer.Expect('xrec_new_variable', 'xRec.Id= xRec.Txt= xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    [Test]
    procedure XRecPlainProc_ChangedInMemory_NotModified()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.Txt := 'db';
        Row.Insert();
        Row.SetCounter(4);
        Row.Txt := 'memory';
        Observer.Observe('xrec_after_insert_and_memory_change', Row.XRecInfo());
        Observer.Expect('xrec_after_insert_and_memory_change', 'xRec.Id= xRec.Txt= xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    [Test]
    procedure XRecPlainProc_AfterGet()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.Txt := 'db';
        Row.Insert();
        Clear(Row);
        Row.Get('A');
        Row.Txt := 'edited';
        Observer.Observe('xrec_after_get_and_edit', Row.XRecInfo());
        Observer.Expect('xrec_after_get_and_edit', 'xRec.Id= xRec.Txt= xRec.globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    [Test]
    procedure XRecPlainProc_GlobalsSetThroughXRecStayVisible()
    var
        Row: Record "PW TG Row";
    begin
        Initialize();
        Row.Id := 'A';
        Row.SetXRecCounter(11);
        Observer.Observe('xrec_counter_after_set_in_plain_proc', Row.XRecInfo());
        Observer.Expect('xrec_counter_after_set_in_plain_proc', 'xRec.Id= xRec.Txt= xRec.globals[C=11 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;

    [Test]
    procedure ArrayOfRecords_EachElementHasItsOwnGlobals()
    var
        A: array[2] of Record "PW TG Row";
    begin
        A[1].SetCounter(3);
        Observer.Observe('a1', A[1].Describe());
        Observer.Observe('a2', A[2].Describe());
        A[2] := A[1];
        Observer.Observe('a2_after_assign', A[2].Describe());
        A[2].Copy(A[1]);
        Observer.Observe('a2_after_copy', A[2].Describe());
        A[1].Id := 'X';
        A[2].SetCounter(8);
        A[2].TransferFields(A[1]);
        Observer.Observe('a2_after_transferfields', A[2].Describe());
        Observer.Expect('a1', 'globals[C=3 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Expect('a2', 'globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Expect('a2_after_assign', 'globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Expect('a2_after_copy', 'globals[C=0 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Expect('a2_after_transferfields', 'globals[C=8 T= F=No D=0 L=0 Dict=0 Inner= Opt=A]');
        Observer.Verify();
    end;
}
