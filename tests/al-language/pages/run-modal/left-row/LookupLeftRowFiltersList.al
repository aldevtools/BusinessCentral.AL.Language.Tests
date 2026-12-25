// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "LR Row" and codeunit "LR Data" of LookupLeftRowCommon.al, own pages, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: what Page.RunModal (SR) and Page.GetRecord of a page variable in lookup mode (VL) hand back after the handler deletes the row (Del) or moves it out of the filter on Grp (ModOut), or with no row (Empty).
// Each expected string has one segment per handler action (none, OK().Invoke(), Cancel().Invoke()): returned Action and Code/Name/Grp/Kind/Num of the record.
// Test name = cell: <page type>_<run form>_<repeater>_<filter shape>_<row state>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 76670 "LR List 1"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76671 "LR List 2"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'), Kind = const('K'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76672 "LR List 3"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = filter('A|C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76673 "LR List 4"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = filter('A..D'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76674 "LR List 5"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = filter('<>X'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76675 "LR List 6"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76676 "LR List 7"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = filter('A..D'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76677 "LR List 8"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76679 "LR List 9"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where("Code" = const('A'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76681 "LR List 10"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Num = const(3));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76682 "LR List 11"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76683 "LR List 12"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'), Kind = const('K'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76684 "LR List 13"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76685 "LR List 14"
{
    PageType = List;
    SourceTable = "LR Row";
    SourceTableView = where("Code" = const('A'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76686 "LR List 15"
{
    PageType = ListPlus;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(G)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76687 "LR List 16"
{
    PageType = ListPlus;
    SourceTable = "LR Row";
    SourceTableView = where(Grp = const('C'));
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76689 "LR List 17"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76690 "LR List 18"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 76633 "LR List Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Data: Codeunit "LR Data";
        State: Text;
        Act: Text;
        Got: Text;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One1('SR', '') + One1('SR', 'OK') + One1('SR', 'Cancel'), 'List_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_SR_none_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One2('SR', '') + One2('SR', 'OK') + One2('SR', 'Cancel'), 'List_SR_none_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure List_SR_none_or_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One3('SR', '') + One3('SR', 'OK') + One3('SR', 'Cancel'), 'List_SR_none_or_ModOut');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure List_SR_none_range_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One4('SR', '') + One4('SR', 'OK') + One4('SR', 'Cancel'), 'List_SR_none_range_ModOut');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure List_SR_none_ne_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One5('SR', '') + One5('SR', 'OK') + One5('SR', 'Cancel'), 'List_SR_none_ne_ModOut');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_SR_none_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One6('SR', '') + One6('SR', 'OK') + One6('SR', 'Cancel'), 'List_SR_none_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_SR_none_both_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One7('SR', '') + One7('SR', 'OK') + One7('SR', 'Cancel'), 'List_SR_none_both_ModOut');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_SR_none_same_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One8('SR', '') + One8('SR', 'OK') + One8('SR', 'Cancel'), 'List_SR_none_same_ModOut');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure List_SR_none_key_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A////7|', One9('SR', '') + One9('SR', 'OK') + One9('SR', 'Cancel'), 'List_SR_none_key_Del');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure List_SR_none_num_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////3|', One10('SR', '') + One10('SR', 'OK') + One10('SR', 'Cancel'), 'List_SR_none_num_Del');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_SR_none_const_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One1('SR', '') + One1('SR', 'OK') + One1('SR', 'Cancel'), 'List_SR_none_const_Del');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One1('VL', '') + One1('VL', 'OK') + One1('VL', 'Cancel'), 'List_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_VL_none_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One2('VL', '') + One2('VL', 'OK') + One2('VL', 'Cancel'), 'List_VL_none_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_VL_none_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One6('VL', '') + One6('VL', 'OK') + One6('VL', 'Cancel'), 'List_VL_none_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_VL_none_both_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One7('VL', '') + One7('VL', 'OK') + One7('VL', 'Cancel'), 'List_VL_none_both_ModOut');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure List_VL_none_same_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One8('VL', '') + One8('VL', 'OK') + One8('VL', 'Cancel'), 'List_VL_none_same_ModOut');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure List_VL_none_key_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A////7|', One9('VL', '') + One9('VL', 'OK') + One9('VL', 'Cancel'), 'List_VL_none_key_Del');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure List_VL_none_num_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////3|', One10('VL', '') + One10('VL', 'OK') + One10('VL', 'Cancel'), 'List_VL_none_num_Del');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure List_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One11('SR', '') + One11('SR', 'OK') + One11('SR', 'Cancel'), 'List_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H12')]
    procedure List_SR_plain_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One12('SR', '') + One12('SR', 'OK') + One12('SR', 'Cancel'), 'List_SR_plain_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H13')]
    procedure List_SR_plain_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One13('SR', '') + One13('SR', 'OK') + One13('SR', 'Cancel'), 'List_SR_plain_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure List_SR_plain_key_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A////7|', One14('SR', '') + One14('SR', 'OK') + One14('SR', 'Cancel'), 'List_SR_plain_key_Del');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure List_VL_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One11('VL', '') + One11('VL', 'OK') + One11('VL', 'Cancel'), 'List_VL_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H15')]
    procedure ListPlus_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One15('SR', '') + One15('SR', 'OK') + One15('SR', 'Cancel'), 'ListPlus_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H16')]
    procedure ListPlus_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One16('SR', '') + One16('SR', 'OK') + One16('SR', 'Cancel'), 'ListPlus_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H15')]
    procedure ListPlus_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One15('VL', '') + One15('VL', 'OK') + One15('VL', 'Cancel'), 'ListPlus_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H17')]
    procedure List_SR_none_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>!TestActionNotFound;LookupCancel:////7|Cancel>LookupCancel:////7|', One17('SR', '') + One17('SR', 'OK') + One17('SR', 'Cancel'), 'List_SR_none_const_Empty');
    end;

    [Test]
    [HandlerFunctions('H18')]
    procedure List_SR_plain_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>!TestActionNotFound;LookupCancel:////7|Cancel>LookupCancel:////7|', One18('SR', '') + One18('SR', 'OK') + One18('SR', 'Cancel'), 'List_SR_plain_const_Empty');
    end;

    // The page shows Code and Name only. Reading another field of the record that GetRecord handed back raises.
    [Test]
    [HandlerFunctions('H17')]
    procedure List_VL_none_const_ModOut_JitLoad()
    begin
        State := 'ModOut';
        asserterror One17('VL', '');
        Assert.ExpectedError('The field ''Grp'' on table ''LR Row'' has changed in the database between initial and JIT load.');
    end;

    // The page shows Code and Name only. Reading another field of the record that GetRecord handed back raises.
    [Test]
    [HandlerFunctions('H17')]
    procedure List_VL_none_const_Del_JitLoad()
    begin
        State := 'Del';
        asserterror One17('VL', '');
        Assert.ExpectedError('JIT loading of field(s): ''Kind'' failed for table: ''LR Row'' identification values: ''Code=''A''''');
    end;

    local procedure One1(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 1";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 1", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H1(var P: TestPage "LR List 1")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk1(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel1(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk1(var P: TestPage "LR List 1")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel1(var P: TestPage "LR List 1")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One2(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 2";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 2", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H2(var P: TestPage "LR List 2")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk2(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel2(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk2(var P: TestPage "LR List 2")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel2(var P: TestPage "LR List 2")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One3(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 3";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 3", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H3(var P: TestPage "LR List 3")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk3(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel3(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk3(var P: TestPage "LR List 3")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel3(var P: TestPage "LR List 3")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One4(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 4";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 4", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H4(var P: TestPage "LR List 4")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk4(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel4(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk4(var P: TestPage "LR List 4")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel4(var P: TestPage "LR List 4")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One5(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 5";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 5", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H5(var P: TestPage "LR List 5")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk5(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel5(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk5(var P: TestPage "LR List 5")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel5(var P: TestPage "LR List 5")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One6(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 6";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 6", Row);
            R := Row;
        end else begin
            Pg.SetTableView(Row);
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H6(var P: TestPage "LR List 6")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk6(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel6(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk6(var P: TestPage "LR List 6")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel6(var P: TestPage "LR List 6")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One7(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 7";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 7", Row);
            R := Row;
        end else begin
            Pg.SetTableView(Row);
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H7(var P: TestPage "LR List 7")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk7(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel7(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk7(var P: TestPage "LR List 7")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel7(var P: TestPage "LR List 7")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One8(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 8";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 8", Row);
            R := Row;
        end else begin
            Pg.SetTableView(Row);
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H8(var P: TestPage "LR List 8")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk8(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel8(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk8(var P: TestPage "LR List 8")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel8(var P: TestPage "LR List 8")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One9(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 9";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 9", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H9(var P: TestPage "LR List 9")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk9(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel9(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk9(var P: TestPage "LR List 9")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel9(var P: TestPage "LR List 9")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One10(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 10";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 10", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H10(var P: TestPage "LR List 10")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk10(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel10(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk10(var P: TestPage "LR List 10")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel10(var P: TestPage "LR List 10")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One11(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 11";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 11", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H11(var P: TestPage "LR List 11")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk11(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel11(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk11(var P: TestPage "LR List 11")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel11(var P: TestPage "LR List 11")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One12(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 12";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 12", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H12(var P: TestPage "LR List 12")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk12(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel12(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk12(var P: TestPage "LR List 12")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel12(var P: TestPage "LR List 12")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One13(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 13";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 13", Row);
            R := Row;
        end else begin
            Pg.SetTableView(Row);
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H13(var P: TestPage "LR List 13")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk13(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel13(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk13(var P: TestPage "LR List 13")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel13(var P: TestPage "LR List 13")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One14(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 14";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 14", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H14(var P: TestPage "LR List 14")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk14(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel14(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk14(var P: TestPage "LR List 14")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel14(var P: TestPage "LR List 14")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One15(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 15";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 15", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H15(var P: TestPage "LR List 15")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk15(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel15(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk15(var P: TestPage "LR List 15")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel15(var P: TestPage "LR List 15")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One16(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 16";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 16", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H16(var P: TestPage "LR List 16")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk16(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel16(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk16(var P: TestPage "LR List 16")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel16(var P: TestPage "LR List 16")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One17(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 17";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 17", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H17(var P: TestPage "LR List 17")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk17(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel17(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk17(var P: TestPage "LR List 17")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel17(var P: TestPage "LR List 17")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One18(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR List 18";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR List 18", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H18(var P: TestPage "LR List 18")
    begin
        Data.Change(State);
        case Act of
            'OK':
                if not TryOk18(P) then
                    Got += '!' + GetLastErrorCode() + ';';
            'Cancel':
                if not TryCancel18(P) then
                    Got += '!' + GetLastErrorCode() + ';';
        end;
    end;

    [TryFunction]
    local procedure TryOk18(var P: TestPage "LR List 18")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel18(var P: TestPage "LR List 18")
    begin
        P.Cancel().Invoke();
    end;
}
