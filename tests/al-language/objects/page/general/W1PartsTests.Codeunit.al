// Probes: md:120 (hidden part and OnInit), md:121 (part close triggers, OnQueryClosePage refusing), md:123 (New / Next on a part with Editable = false),
// md:124 (Visible / Enabled of a part), md:125 (part position after the host or provider moves), md:126 (pending part row saved before the host moves),
// md:127 (SubPageView and SubPageLink on the same field).

table 69236 "W1 Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; HdrId; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    begin
        if Name = 'refuse' then
            Error('W1 insert refused');
    end;

    trigger OnModify()
    begin
        if Name = 'refuse' then
            Error('W1 modify refused');
    end;
}

codeunit 69247 "W1 Part Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        RefuseClose: Boolean;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;

    procedure SetRefuseClose(NewValue: Boolean)
    begin
        RefuseClose := NewValue;
    end;

    procedure GetRefuseClose(): Boolean
    begin
        exit(RefuseClose);
    end;
}

page 69327 "W1 Line Part"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Line";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { }
                field(HdrId; Rec.HdrId) { }
                field(Name; Rec.Name) { }
            }
        }
    }

    var
        Log: Codeunit "W1 Part Log";

    trigger OnInit()
    begin
        Log.Add('p.OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('p.OnOpenPage');
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('p.OnQueryClosePage(' + Format(CloseAction) + ')');
        exit(not Log.GetRefuseClose());
    end;

    trigger OnClosePage()
    begin
        Log.Add('p.OnClosePage');
    end;
}

page 69328 "W1 Part Host"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                SubPageLink = HdrId = field(Id);
            }
            part(ReadOnlyPart; "W1 Line Part")
            {
                Editable = false;
                SubPageLink = HdrId = field(Id);
            }
            part(DisabledPart; "W1 Line Part")
            {
                Enabled = false;
                SubPageLink = HdrId = field(Id);
            }
            part(EnabledExprPart; "W1 Line Part")
            {
                Enabled = EnabledVar;
                SubPageLink = HdrId = field(Id);
            }
            part(VisibleExprPart; "W1 Line Part")
            {
                Visible = VisibleVar;
                SubPageLink = HdrId = field(Id);
            }
            group(HiddenGroup)
            {
                Visible = false;
                part(PartInHiddenGroup; "W1 Line Part")
                {
                    SubPageLink = HdrId = field(Id);
                }
            }
        }
    }

    var
        EnabledVar: Boolean;
        VisibleVar: Boolean;

    trigger OnInit()
    begin
        VisibleVar := true;
    end;
}

page 69329 "W1 Part Host Expr"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                Visible = ShowPart;
                SubPageLink = HdrId = field(Id);
            }
        }
    }

    var
        ShowPart: Boolean;
        Log: Codeunit "W1 Part Log";

    trigger OnInit()
    begin
        Log.Add('h.OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('h.OnOpenPage');
    end;
}

page 69330 "W1 Part Host Static"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                Visible = false;
                SubPageLink = HdrId = field(Id);
            }
        }
    }

    var
        Log: Codeunit "W1 Part Log";

    trigger OnInit()
    begin
        Log.Add('h.OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('h.OnOpenPage');
    end;
}

page 69331 "W1 Part Host Shown"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                SubPageLink = HdrId = field(Id);
            }
        }
    }

    var
        Log: Codeunit "W1 Part Log";

    trigger OnInit()
    begin
        Log.Add('h.OnInit');
    end;

    trigger OnOpenPage()
    begin
        Log.Add('h.OnOpenPage');
    end;
}

page 69332 "W1 Part Host View"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                SubPageView = where(HdrId = const(2));
                SubPageLink = HdrId = field(Id);
            }
        }
    }
}

page 69333 "W1 Part Host Prov"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "W1 Hdr";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id) { }
            part(Lines; "W1 Line Part")
            {
                SubPageLink = HdrId = field(Id);
            }
            part(Detail; "W1 Line Part")
            {
                Provider = Lines;
                SubPageLink = HdrId = field(Id);
            }
        }
    }
}

codeunit 69306 "W1 Parts Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "W1 Part Log";

    local procedure Seed()
    var
        Hdr: Record "W1 Hdr";
        Line: Record "W1 Line";
    begin
        Hdr.DeleteAll();
        Line.DeleteAll();
        Hdr.Id := 1;
        Hdr.Insert();
        Hdr.Id := 2;
        Hdr.Insert();
        Hdr.Id := 3;
        Hdr.Insert();
        InsertLine(11, 1, 'a');
        InsertLine(12, 1, 'b');
        InsertLine(13, 1, 'c');
        InsertLine(21, 3, 'x');
        InsertLine(22, 3, 'y');
        InsertLine(31, 11, 'd1');
        InsertLine(32, 11, 'd2');
        InsertLine(33, 12, 'e1');
        InsertLine(41, 2, 'h2');
        InsertLine(90, 0, 'blank-linked');
        Log.SetRefuseClose(false);
        Log.Take();
    end;

    local procedure InsertLine(Id: Integer; HdrId: Integer; Name: Text)
    var
        Line: Record "W1 Line";
    begin
        Line.Init();
        Line.Id := Id;
        Line.HdrId := HdrId;
        Line.Name := CopyStr(Name, 1, MaxStrLen(Line.Name));
        Line.Insert();
    end;

    local procedure LinesRows(var Host: TestPage "W1 Part Host"): Text
    var
        Result: Text;
    begin
        if Host.Lines.First() then
            repeat
                Result += Host.Lines.Id.Value() + ' ';
            until not Host.Lines.Next();
        exit(Result);
    end;

    // ---------- md:121 ----------

    [TryFunction]
    local procedure TryCloseHost(var Host: TestPage "W1 Part Host")
    begin
        Host.Close();
    end;

    [Test]
    procedure PartOnQueryClosePage_ReturnsFalse_WhenTheHostCloses()
    var
        Host: TestPage "W1 Part Host";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Log.Take();
        Log.SetRefuseClose(true);
        if TryCloseHost(Host) then
            Observer.Observe('close_refused_by_part', 'ok')
        else
            Observer.ObserveError('close_refused_by_part');
        Observer.Observe('log', Log.Take());
        Log.SetRefuseClose(false);
        if TryCloseHost(Host) then
            Observer.Observe('close_again', 'ok')
        else
            Observer.ObserveError('close_again');
        Observer.Observe('log_again', Log.Take());
        Observer.Expect('close_refused_by_part', 'ok');
        Observer.Expect('log', 'p.OnQueryClosePage(None);');
        Observer.Expect('close_again|text', 'The TestPage is not open.');
        Observer.Expect('close_again|code', 'TestPageNotOpened');
        Observer.Expect('log_again', '');
        Observer.Verify();
    end;

    // ---------- md:125 ----------

    [Test]
    procedure Part_Position_WhenTheHostReturnsToARow()
    var
        Host: TestPage "W1 Part Host";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Host.GoToKey(1);
        Observer.Observe('host1_part_row', Host.Lines.Id.Value());
        Host.Lines.Last();
        Observer.Observe('host1_part_after_last', Host.Lines.Id.Value());
        Host.GoToKey(3);
        Observer.Observe('host3_part_row', Host.Lines.Id.Value());
        Host.GoToKey(1);
        Observer.Observe('back_on_host1_part_row', Host.Lines.Id.Value());
        Host.Lines.GoToKey(12);
        Host.GoToKey(2);
        Observer.Observe('host2_part_row', Host.Lines.Id.Value());
        Host.GoToKey(1);
        Observer.Observe('back_again_on_host1_part_row', Host.Lines.Id.Value());
        Host.Close();
        Observer.Expect('host1_part_row', '11');
        Observer.Expect('host1_part_after_last', '13');
        Observer.Expect('host3_part_row', '22');
        Observer.Expect('back_on_host1_part_row', '13');
        Observer.Expect('host2_part_row', '41');
        Observer.Expect('back_again_on_host1_part_row', '13');
        Observer.Verify();
    end;

    [Test]
    procedure Part_Position_HostShowsNoRow()
    var
        Host: TestPage "W1 Part Host";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Host.GoToKey(1);
        Host.Filter.SetFilter(Id, '99');
        Observer.Observe('host_id', Host.Id.Value());
        Observer.Observe('part_first', Format(Host.Lines.First()));
        Observer.Observe('part_row', Host.Lines.Id.Value());
        Observer.Observe('part_rows', LinesRows(Host));
        Host.Close();
        Observer.Expect('host_id', '');
        Observer.Expect('part_first', 'No');
        Observer.Expect('part_row', '0');
        Observer.Expect('part_rows', '');
        Observer.Verify();
    end;

    // ---------- md:126 ----------

    [Test]
    procedure PendingPartEdit_IsSavedBeforeTheHostMoves()
    var
        Host: TestPage "W1 Part Host";
        Line: Record "W1 Line";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Host.GoToKey(1);
        Host.Lines.GoToKey(12);
        Host.Lines.Name.SetValue('pend');
        Line.Get(12);
        Observer.Observe('stored_before_move', Line.Name);
        Host.GoToKey(3);
        Line.Get(12);
        Observer.Observe('stored_after_host_move', Line.Name);
        Host.GoToKey(1);
        Observer.Observe('rows_back', LinesRows(Host));
        Host.Close();
        Observer.Expect('stored_before_move', 'b');
        Observer.Expect('stored_after_host_move', 'pend');
        Observer.Expect('rows_back', '11 12 13 0 ');
        Observer.Verify();
    end;

    [Test]
    procedure PendingPartEdit_IsSavedBeforeTheHostCloses()
    var
        Host: TestPage "W1 Part Host";
        Line: Record "W1 Line";
        Observer: Codeunit "Probe Observer";
    begin
        Seed();
        Host.OpenEdit();
        Host.GoToKey(1);
        Host.Lines.GoToKey(12);
        Host.Lines.Name.SetValue('pend');
        Host.Close();
        Line.Get(12);
        Observer.Observe('stored_after_host_close', Line.Name);
        Observer.Expect('stored_after_host_close', 'pend');
        Observer.Verify();
    end;
}
