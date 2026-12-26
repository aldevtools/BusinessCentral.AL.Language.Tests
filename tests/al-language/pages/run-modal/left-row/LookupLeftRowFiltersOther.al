// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal--method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "LR Row" and codeunit "LR Data" of LookupLeftRowCommon.al, own pages, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: what Page.RunModal (SR) and Page.GetRecord of a page variable in lookup mode (VL) hand back after the handler deletes the row (Del) or moves it out of the filter on Grp (ModOut), or with no row (Empty).
// Each expected string has one segment per handler action (none, OK().Invoke(), Cancel().Invoke()): returned Action and Code/Name/Grp/Kind/Num of the record.
// Test name = cell: <page type>_<run form>_<repeater>_<filter shape>_<row state>.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 76691 "LR Other 1"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76692 "LR Other 2"
{
    PageType = Card;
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
            }
        }
    }
}

page 76693 "LR Other 3"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76694 "LR Other 4"
{
    PageType = Card;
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
            }
        }
    }
}

page 76695 "LR Other 5"
{
    PageType = Card;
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

page 76696 "LR Other 6"
{
    PageType = Card;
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

page 76697 "LR Other 7"
{
    PageType = Card;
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

page 76698 "LR Other 8"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
                field(Grp; Rec.Grp) { ApplicationArea = All; }
                field(Kind; Rec.Kind) { ApplicationArea = All; }
                field(Num; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76699 "LR Other 9"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76700 "LR Other 10"
{
    PageType = Card;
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
            }
        }
    }
}

page 76701 "LR Other 11"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76702 "LR Other 12"
{
    PageType = Document;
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

page 76706 "LR Other 13"
{
    PageType = Document;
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

page 76707 "LR Other 14"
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
                field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 76708 "LR Other 15"
{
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

page 76709 "LR Other 16"
{
    PageType = Worksheet;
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

page 76710 "LR Other 17"
{
    PageType = Worksheet;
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
            }
        }
    }
}

page 76711 "LR Other 18"
{
    PageType = Worksheet;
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

codeunit 76634 "LR Other Tests"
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
    procedure Card_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One1('SR', '') + One1('SR', 'OK') + One1('SR', 'Cancel'), 'Card_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure Card_SR_none_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One2('SR', '') + One2('SR', 'OK') + One2('SR', 'Cancel'), 'Card_SR_none_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_SR_none_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One3('SR', '') + One3('SR', 'OK') + One3('SR', 'Cancel'), 'Card_SR_none_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure Card_SR_none_const_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One1('SR', '') + One1('SR', 'OK') + One1('SR', 'Cancel'), 'Card_SR_none_const_Del');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure Card_SR_none_two_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One2('SR', '') + One2('SR', 'OK') + One2('SR', 'Cancel'), 'Card_SR_none_two_Del');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure Card_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One1('VL', '') + One1('VL', 'OK') + One1('VL', 'Cancel'), 'Card_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure Card_VL_none_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One2('VL', '') + One2('VL', 'OK') + One2('VL', 'Cancel'), 'Card_VL_none_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_VL_none_or_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One4('VL', '') + One4('VL', 'OK') + One4('VL', 'Cancel'), 'Card_VL_none_or_ModOut');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_VL_none_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One3('VL', '') + One3('VL', 'OK') + One3('VL', 'Cancel'), 'Card_VL_none_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure Card_SR_none_key_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A////7|', One5('SR', '') + One5('SR', 'OK') + One5('SR', 'Cancel'), 'Card_SR_none_key_Del');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure Card_SR_none_num_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////3|', One6('SR', '') + One6('SR', 'OK') + One6('SR', 'Cancel'), 'Card_SR_none_num_Del');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure Card_SR_none_both_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One7('SR', '') + One7('SR', 'OK') + One7('SR', 'Cancel'), 'Card_SR_none_both_ModOut');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_VL_none_same_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One8('VL', '') + One8('VL', 'OK') + One8('VL', 'Cancel'), 'Card_VL_none_same_ModOut');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure Card_VL_none_key_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A////7|', One5('VL', '') + One5('VL', 'OK') + One5('VL', 'Cancel'), 'Card_VL_none_key_Del');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One9('SR', '') + One9('SR', 'OK') + One9('SR', 'Cancel'), 'Card_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_SR_plain_const_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One9('SR', '') + One9('SR', 'OK') + One9('SR', 'Cancel'), 'Card_SR_plain_const_Del');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Card_SR_plain_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One10('SR', '') + One10('SR', 'OK') + One10('SR', 'Cancel'), 'Card_SR_plain_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure Card_SR_plain_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One11('SR', '') + One11('SR', 'OK') + One11('SR', 'Cancel'), 'Card_SR_plain_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_VL_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One9('VL', '') + One9('VL', 'OK') + One9('VL', 'Cancel'), 'Card_VL_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure Card_VL_plain_caller_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One11('VL', '') + One11('VL', 'OK') + One11('VL', 'Cancel'), 'Card_VL_plain_caller_ModOut');
    end;

    [Test]
    [HandlerFunctions('H12')]
    procedure Document_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One12('SR', '') + One12('SR', 'OK') + One12('SR', 'Cancel'), 'Document_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H13')]
    procedure Document_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One13('SR', '') + One13('SR', 'OK') + One13('SR', 'Cancel'), 'Document_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H12')]
    procedure Document_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One12('VL', '') + One12('VL', 'OK') + One12('VL', 'Cancel'), 'Document_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure None_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:A/stored/X/K/3|', One14('SR', '') + One14('SR', 'OK') + One14('SR', 'Cancel'), 'None_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H15')]
    procedure None_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One15('SR', '') + One15('SR', 'OK') + One15('SR', 'Cancel'), 'None_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H14')]
    procedure None_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One14('VL', '') + One14('VL', 'OK') + One14('VL', 'Cancel'), 'None_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H16')]
    procedure Worksheet_SR_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One16('SR', '') + One16('SR', 'OK') + One16('SR', 'Cancel'), 'Worksheet_SR_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H16')]
    procedure Worksheet_VL_none_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One16('VL', '') + One16('VL', 'OK') + One16('VL', 'Cancel'), 'Worksheet_VL_none_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H17')]
    procedure Worksheet_SR_none_two_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C/K/7|', One17('SR', '') + One17('SR', 'OK') + One17('SR', 'Cancel'), 'Worksheet_SR_none_two_ModOut');
    end;

    [Test]
    [HandlerFunctions('H16')]
    procedure Worksheet_SR_none_const_Del()
    begin
        State := 'Del';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel://C//7|', One16('SR', '') + One16('SR', 'OK') + One16('SR', 'Cancel'), 'Worksheet_SR_none_const_Del');
    end;

    [Test]
    [HandlerFunctions('H18')]
    procedure Worksheet_SR_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One18('SR', '') + One18('SR', 'OK') + One18('SR', 'Cancel'), 'Worksheet_SR_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H18')]
    procedure Worksheet_VL_plain_const_ModOut()
    begin
        State := 'ModOut';
        Assert.AreEqual('>LookupCancel:A/stored/C/K/3|OK>LookupOK:A/stored/C/K/3|Cancel>LookupCancel:////7|', One18('VL', '') + One18('VL', 'OK') + One18('VL', 'Cancel'), 'Worksheet_VL_plain_const_ModOut');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure Card_SR_none_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>!TestActionNotFound;LookupCancel:////7|Cancel>LookupCancel:////7|', One1('SR', '') + One1('SR', 'OK') + One1('SR', 'Cancel'), 'Card_SR_none_const_Empty');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_SR_plain_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>LookupOK:////7|Cancel>LookupCancel:////7|', One9('SR', '') + One9('SR', 'OK') + One9('SR', 'Cancel'), 'Card_SR_plain_const_Empty');
    end;

    [Test]
    [HandlerFunctions('H16')]
    procedure Worksheet_SR_none_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>!TestActionNotFound;LookupCancel:////7|Cancel>LookupCancel:////7|', One16('SR', '') + One16('SR', 'OK') + One16('SR', 'Cancel'), 'Worksheet_SR_none_const_Empty');
    end;

    [Test]
    [HandlerFunctions('H18')]
    procedure Worksheet_SR_plain_const_Empty()
    begin
        State := 'Empty';
        Assert.AreEqual('>LookupCancel:////7|OK>LookupOK:////7|Cancel>LookupCancel:////7|', One18('SR', '') + One18('SR', 'OK') + One18('SR', 'Cancel'), 'Worksheet_SR_plain_const_Empty');
    end;

    local procedure One1(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 1";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 1", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H1(var P: TestPage "LR Other 1")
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
    local procedure TryOk1(var P: TestPage "LR Other 1")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel1(var P: TestPage "LR Other 1")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One2(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 2";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 2", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H2(var P: TestPage "LR Other 2")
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
    local procedure TryOk2(var P: TestPage "LR Other 2")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel2(var P: TestPage "LR Other 2")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One3(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 3";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 3", Row);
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
    procedure H3(var P: TestPage "LR Other 3")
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
    local procedure TryOk3(var P: TestPage "LR Other 3")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel3(var P: TestPage "LR Other 3")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One4(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 4";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 4", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H4(var P: TestPage "LR Other 4")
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
    local procedure TryOk4(var P: TestPage "LR Other 4")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel4(var P: TestPage "LR Other 4")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One5(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 5";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 5", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H5(var P: TestPage "LR Other 5")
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
    local procedure TryOk5(var P: TestPage "LR Other 5")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel5(var P: TestPage "LR Other 5")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One6(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 6";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 6", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H6(var P: TestPage "LR Other 6")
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
    local procedure TryOk6(var P: TestPage "LR Other 6")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel6(var P: TestPage "LR Other 6")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One7(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 7";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 7", Row);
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
    procedure H7(var P: TestPage "LR Other 7")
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
    local procedure TryOk7(var P: TestPage "LR Other 7")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel7(var P: TestPage "LR Other 7")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One8(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 8";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 8", Row);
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
    procedure H8(var P: TestPage "LR Other 8")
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
    local procedure TryOk8(var P: TestPage "LR Other 8")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel8(var P: TestPage "LR Other 8")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One9(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 9";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 9", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H9(var P: TestPage "LR Other 9")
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
    local procedure TryOk9(var P: TestPage "LR Other 9")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel9(var P: TestPage "LR Other 9")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One10(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 10";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 10", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H10(var P: TestPage "LR Other 10")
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
    local procedure TryOk10(var P: TestPage "LR Other 10")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel10(var P: TestPage "LR Other 10")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One11(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 11";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        Row.SetRange(Grp, 'C');
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 11", Row);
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
    procedure H11(var P: TestPage "LR Other 11")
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
    local procedure TryOk11(var P: TestPage "LR Other 11")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel11(var P: TestPage "LR Other 11")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One12(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 12";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 12", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H12(var P: TestPage "LR Other 12")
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
    local procedure TryOk12(var P: TestPage "LR Other 12")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel12(var P: TestPage "LR Other 12")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One13(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 13";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 13", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H13(var P: TestPage "LR Other 13")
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
    local procedure TryOk13(var P: TestPage "LR Other 13")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel13(var P: TestPage "LR Other 13")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One14(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 14";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 14", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H14(var P: TestPage "LR Other 14")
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
    local procedure TryOk14(var P: TestPage "LR Other 14")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel14(var P: TestPage "LR Other 14")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One15(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 15";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 15", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H15(var P: TestPage "LR Other 15")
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
    local procedure TryOk15(var P: TestPage "LR Other 15")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel15(var P: TestPage "LR Other 15")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One16(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 16";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 16", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H16(var P: TestPage "LR Other 16")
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
    local procedure TryOk16(var P: TestPage "LR Other 16")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel16(var P: TestPage "LR Other 16")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One17(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 17";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 17", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H17(var P: TestPage "LR Other 17")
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
    local procedure TryOk17(var P: TestPage "LR Other 17")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel17(var P: TestPage "LR Other 17")
    begin
        P.Cancel().Invoke();
    end;

    local procedure One18(Form: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Other 18";
        Ret: Action;
    begin
        Data.PrepareOne(Row, R, State);
        Act := DoAct;
        Got := '';
        if Form = 'SR' then begin
            Ret := Page.RunModal(Page::"LR Other 18", Row);
            R := Row;
        end else begin
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(DoAct + '>' + Got + Format(Ret) + ':' + Data.Show(R) + '|');
    end;

    [ModalPageHandler]
    procedure H18(var P: TestPage "LR Other 18")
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
    local procedure TryOk18(var P: TestPage "LR Other 18")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryCancel18(var P: TestPage "LR Other 18")
    begin
        P.Cancel().Invoke();
    end;
}
