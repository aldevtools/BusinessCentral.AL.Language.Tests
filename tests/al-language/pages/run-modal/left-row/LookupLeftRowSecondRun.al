// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "LR Row" and codeunit "LR Data" of LookupLeftRowCommon.al, own pages, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: a second run of one page variable (ok, ca: the first run ends with OK or Cancel), SetRecord (sr) or SetTableView (st) between Cancel and GetRecord, and three rows (n). The handler of the last run changes the row and invokes Cancel.
// Expected string: <Code the page showed>><returned Action>:Code/Name/Grp/Kind/Num of the record.
// Test name = cell: <page type>_<repeater>_<form>_<row change>. Forms start with VL (no setter), SR (SetRecord), ST (SetTableView), STSR (both), STAT (static RunModal).
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 76725 "LR Second 1"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76726 "LR Second 2"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                Editable = false;
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76727 "LR Second 3"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                repeater(Rows)
                {
                    field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
                }
            }
        }
    }
}

page 76728 "LR Second 4"
{
    PageType = Card;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76729 "LR Second 5"
{
    PageType = List;
    SourceTable = "LR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76730 "LR Second 6"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76731 "LR Second 7"
{
    PageType = Card;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76732 "LR Second 8"
{
    PageType = List;
    SourceTable = "LR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76735 "LR Second 9"
{
    PageType = Card;
    SourceTable = "LR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76736 "LR Second 10"
{
    PageType = Card;
    SourceTable = "LR Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76737 "LR Second 11"
{
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 76640 "LR Second Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "LR Data";
        State: Text;
        Act: Text;
        Got: Text;
        First: Text;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_plain_SRn_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:B/storedB/C/K/3', One1('SRn', 'Mod2A', 'Cancel'), 'List_plain_SRn_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_plain_SRn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One1('SRn', 'Mod3B', 'Cancel'), 'List_plain_SRn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_plain_SRn_Del3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One1('SRn', 'Del3B', 'Cancel'), 'List_plain_SRn_Del3B');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_plain_SRn_Mod3C()
    begin
        Assert.AreEqual('C>LookupCancel:B/storedB/C/K/3', One1('SRn', 'Mod3C', 'Cancel'), 'List_plain_SRn_Mod3C');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_noedit_SRn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One2('SRn', 'Mod3B', 'Cancel'), 'List_noedit_SRn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure List_group_SRn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One3('SRn', 'Mod3B', 'Cancel'), 'List_group_SRn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SRn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One4('SRn', 'Mod3B', 'Cancel'), 'Card_plain_SRn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_plain_STATn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One1('STATn', 'Mod3B', 'Cancel'), 'List_plain_STATn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure List_plain_STSRn_Mod3B()
    begin
        Assert.AreEqual('B>LookupCancel:A/storedA/C/K/3', One5('STSRn', 'Mod3B', 'Cancel'), 'List_plain_STSRn_Mod3B');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_VLsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One6('VLsr', 'Mod1', 'Cancel'), 'List_none_VLsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_VLsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One7('VLsr', 'Mod1', 'Cancel'), 'Card_none_VLsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_VLsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One4('VLsr', 'Mod1', 'Cancel'), 'Card_plain_VLsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One6('SRsr', 'Mod1', 'Cancel'), 'List_none_SRsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_SRsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One7('SRsr', 'Mod1', 'Cancel'), 'Card_none_SRsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SRsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One4('SRsr', 'Mod1', 'Cancel'), 'Card_plain_SRsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_none_STsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One8('STsr', 'Mod1', 'Cancel'), 'List_none_STsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_none_STsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One9('STsr', 'Mod1', 'Cancel'), 'Card_none_STsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Card_plain_STsr_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One10('STsr', 'Mod1', 'Cancel'), 'Card_plain_STsr_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRsr_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/later/C/Z/5', One6('SRsr', 'Del1', 'Cancel'), 'List_none_SRsr_Del1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_VLok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One6('VLok', 'Mod1', 'Cancel'), 'List_none_VLok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_VLok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One7('VLok', 'Mod1', 'Cancel'), 'Card_none_VLok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_VLok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One4('VLok', 'Mod1', 'Cancel'), 'Card_plain_VLok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One6('SRok', 'Mod1', 'Cancel'), 'List_none_SRok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_SRok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One7('SRok', 'Mod1', 'Cancel'), 'Card_none_SRok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SRok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One4('SRok', 'Mod1', 'Cancel'), 'Card_plain_SRok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_VLca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One6('VLca', 'Mod1', 'Cancel'), 'List_none_VLca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_VLca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One7('VLca', 'Mod1', 'Cancel'), 'Card_none_VLca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_VLca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One4('VLca', 'Mod1', 'Cancel'), 'Card_plain_VLca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One6('SRca', 'Mod1', 'Cancel'), 'List_none_SRca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_SRca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One7('SRca', 'Mod1', 'Cancel'), 'Card_none_SRca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SRca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One4('SRca', 'Mod1', 'Cancel'), 'Card_plain_SRca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_none_STok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One8('STok', 'Mod1', 'Cancel'), 'List_none_STok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_none_STok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One9('STok', 'Mod1', 'Cancel'), 'Card_none_STok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Card_plain_STok_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One10('STok', 'Mod1', 'Cancel'), 'Card_plain_STok_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_none_STca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One8('STca', 'Mod1', 'Cancel'), 'List_none_STca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_none_STca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One9('STca', 'Mod1', 'Cancel'), 'Card_none_STca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Card_plain_STca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One10('STca', 'Mod1', 'Cancel'), 'Card_plain_STca_Mod1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One6('SRst', 'Mod1', 'Cancel'), 'List_none_SRst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_SRst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One7('SRst', 'Mod1', 'Cancel'), 'Card_none_SRst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SRst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One4('SRst', 'Mod1', 'Cancel'), 'Card_plain_SRst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_none_STst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One8('STst', 'Mod1', 'Cancel'), 'List_none_STst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_none_STst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One9('STst', 'Mod1', 'Cancel'), 'Card_none_STst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Card_plain_STst_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:////7', One10('STst', 'Mod1', 'Cancel'), 'Card_plain_STst_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_VLok_Del1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One7('VLok', 'Del1', 'Cancel'), 'Card_none_VLok_Del1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_VLca_Del1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One7('VLca', 'Del1', 'Cancel'), 'Card_none_VLca_Del1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_none_SRst_Del1()
    begin
        Assert.AreEqual('A>LookupCancel://C//7', One7('SRst', 'Del1', 'Cancel'), 'Card_none_SRst_Del1');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure None_none_VLca_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/X/K/3', One11('VLca', 'Mod1', 'Cancel'), 'None_none_VLca_Mod1');
    end;

    local procedure One1(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 1";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Second 1", Row);
            R := Row;
        end else begin
            if Form.StartsWith('SR') or Form.StartsWith('STSR') then
                Pg.SetRecord(Row);
            Pg.LookupMode(true);
            if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
                First := CopyStr(Form, StrLen(Form) - 1);
                Ret := Pg.RunModal();
            end;
            First := '';
            Ret := Pg.RunModal();
            if Form.EndsWith('sr') or Form.EndsWith('st') then begin
                Row.Name := 'later';
                if Form.EndsWith('sr') then
                    Pg.SetRecord(Row)
                else
                    Pg.SetTableView(Row);
            end;
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H1(var P: TestPage "LR Second 1")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One2(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 2";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H2(var P: TestPage "LR Second 2")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One3(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 3";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H3(var P: TestPage "LR Second 3")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One4(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 4";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H4(var P: TestPage "LR Second 4")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One5(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 5";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('ST') and not Form.StartsWith('STAT') then
            Row.SetRange(Grp, 'C');
        if Form.StartsWith('ST') then
            Pg.SetTableView(Row);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H5(var P: TestPage "LR Second 5")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One6(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 6";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H6(var P: TestPage "LR Second 6")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One7(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 7";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H7(var P: TestPage "LR Second 7")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One8(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 8";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('ST') and not Form.StartsWith('STAT') then
            Row.SetRange(Grp, 'C');
        if Form.StartsWith('ST') then
            Pg.SetTableView(Row);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H8(var P: TestPage "LR Second 8")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One9(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 9";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('ST') and not Form.StartsWith('STAT') then
            Row.SetRange(Grp, 'C');
        if Form.StartsWith('ST') then
            Pg.SetTableView(Row);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H9(var P: TestPage "LR Second 9")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One10(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 10";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('ST') and not Form.StartsWith('STAT') then
            Row.SetRange(Grp, 'C');
        if Form.StartsWith('ST') then
            Pg.SetTableView(Row);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H10(var P: TestPage "LR Second 10")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;

    local procedure One11(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Second 11";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        First := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('SR') or Form.StartsWith('STSR') then
            Pg.SetRecord(Row);
        Pg.LookupMode(true);
        if Form.EndsWith('ok') or Form.EndsWith('ca') then begin
            First := CopyStr(Form, StrLen(Form) - 1);
            Ret := Pg.RunModal();
        end;
        First := '';
        Ret := Pg.RunModal();
        if Form.EndsWith('sr') or Form.EndsWith('st') then begin
            Row.Name := 'later';
            if Form.EndsWith('sr') then
                Pg.SetRecord(Row)
            else
                Pg.SetTableView(Row);
        end;
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H11(var P: TestPage "LR Second 11")
    begin
        if First <> '' then begin
            if First = 'ok' then
                P.OK().Invoke()
            else
                P.Cancel().Invoke();
            exit;
        end;
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        P.Cancel().Invoke();
    end;
}
