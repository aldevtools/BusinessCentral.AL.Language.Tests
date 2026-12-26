// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setrecord-method
// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Fixtures used: table "LR Row" and codeunit "LR Data" of LookupLeftRowCommon.al, own pages, Library Assert.
// Probe (values observed on BC 28.5; not observed on BC 27 or 29). Area: what the caller gets after SetRecord, SetTableView, both, neither, or the static Page.RunModal with a record, when the handler moves the shown row out of the view (Mod) or deletes it (Del).
// Expected string: three runs, for no action, OK() and Cancel(), each <Code the page showed>><returned Action>:Code/Name/Grp/Kind/Num of the record.
// Test name = cell: <page type>_<repeater>_<form>_<row change><row count><row>. Form: VL no setter, SR, ST, SRST, STSR, STAT static.
// local object: the page shapes are what the tests check
// BC versions: 27, 28, 29

page 76712 "LR Setter 1"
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

page 76713 "LR Setter 2"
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

page 76714 "LR Setter 3"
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

page 76715 "LR Setter 4"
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

page 76716 "LR Setter 5"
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
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76717 "LR Setter 6"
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

page 76718 "LR Setter 7"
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

page 76719 "LR Setter 8"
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

page 76720 "LR Setter 9"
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

page 76721 "LR Setter 10"
{
    PageType = Worksheet;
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

page 76722 "LR Setter 11"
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
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

page 76723 "LR Setter 12"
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

page 76724 "LR Setter 13"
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
                field(CodeF; Rec."Code") { ApplicationArea = All; }
                field(NameF; Rec.Name) { ApplicationArea = All; }
                field(GrpF; Rec.Grp) { ApplicationArea = All; }
                field(KindF; Rec.Kind) { ApplicationArea = All; }
                field(NumF; Rec.Num) { ApplicationArea = All; }
            }
        }
    }
}

codeunit 76639 "LR Setter Tests"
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
    procedure List_none_VL_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One1('VL', 'Mod1', 'none') + '|' + One1('VL', 'Mod1', 'OK') + '|' + One1('VL', 'Mod1', 'Cancel'), 'List_none_VL_Mod1');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_VL_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One2('VL', 'Mod1', 'none') + '|' + One2('VL', 'Mod1', 'OK') + '|' + One2('VL', 'Mod1', 'Cancel'), 'List_plain_VL_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_VL_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One3('VL', 'Mod1', 'none') + '|' + One3('VL', 'Mod1', 'OK') + '|' + One3('VL', 'Mod1', 'Cancel'), 'Card_none_VL_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_VL_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One4('VL', 'Mod1', 'none') + '|' + One4('VL', 'Mod1', 'OK') + '|' + One4('VL', 'Mod1', 'Cancel'), 'Card_plain_VL_Mod1');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure Worksheet_none_VL_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One5('VL', 'Mod1', 'none') + '|' + One5('VL', 'Mod1', 'OK') + '|' + One5('VL', 'Mod1', 'Cancel'), 'Worksheet_none_VL_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_VL_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One3('VL', 'Del1', 'none') + '|' + One3('VL', 'Del1', 'OK') + '|' + One3('VL', 'Del1', 'Cancel'), 'Card_none_VL_Del1');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One1('SR', 'Mod1', 'none') + '|' + One1('SR', 'Mod1', 'OK') + '|' + One1('SR', 'Mod1', 'Cancel'), 'List_none_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One2('SR', 'Mod1', 'none') + '|' + One2('SR', 'Mod1', 'OK') + '|' + One2('SR', 'Mod1', 'Cancel'), 'List_plain_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/X/K/3', One3('SR', 'Mod1', 'none') + '|' + One3('SR', 'Mod1', 'OK') + '|' + One3('SR', 'Mod1', 'Cancel'), 'Card_none_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One4('SR', 'Mod1', 'none') + '|' + One4('SR', 'Mod1', 'OK') + '|' + One4('SR', 'Mod1', 'Cancel'), 'Card_plain_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure Worksheet_none_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One5('SR', 'Mod1', 'none') + '|' + One5('SR', 'Mod1', 'OK') + '|' + One5('SR', 'Mod1', 'Cancel'), 'Worksheet_none_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_SR_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One3('SR', 'Del1', 'none') + '|' + One3('SR', 'Del1', 'OK') + '|' + One3('SR', 'Del1', 'Cancel'), 'Card_none_SR_Del1');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_STAT_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One1('STAT', 'Mod1', 'none') + '|' + One1('STAT', 'Mod1', 'OK') + '|' + One1('STAT', 'Mod1', 'Cancel'), 'List_none_STAT_Mod1');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_STAT_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One2('STAT', 'Mod1', 'none') + '|' + One2('STAT', 'Mod1', 'OK') + '|' + One2('STAT', 'Mod1', 'Cancel'), 'List_plain_STAT_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_STAT_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/X/K/3', One3('STAT', 'Mod1', 'none') + '|' + One3('STAT', 'Mod1', 'OK') + '|' + One3('STAT', 'Mod1', 'Cancel'), 'Card_none_STAT_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_STAT_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One4('STAT', 'Mod1', 'none') + '|' + One4('STAT', 'Mod1', 'OK') + '|' + One4('STAT', 'Mod1', 'Cancel'), 'Card_plain_STAT_Mod1');
    end;

    [Test]
    [HandlerFunctions('H5')]
    procedure Worksheet_none_STAT_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One5('STAT', 'Mod1', 'none') + '|' + One5('STAT', 'Mod1', 'OK') + '|' + One5('STAT', 'Mod1', 'Cancel'), 'Worksheet_none_STAT_Mod1');
    end;

    [Test]
    [HandlerFunctions('H3')]
    procedure Card_none_STAT_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One3('STAT', 'Del1', 'none') + '|' + One3('STAT', 'Del1', 'OK') + '|' + One3('STAT', 'Del1', 'Cancel'), 'Card_none_STAT_Del1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_ST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One6('ST', 'Mod1', 'none') + '|' + One6('ST', 'Mod1', 'OK') + '|' + One6('ST', 'Mod1', 'Cancel'), 'List_none_ST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_ST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One7('ST', 'Mod1', 'none') + '|' + One7('ST', 'Mod1', 'OK') + '|' + One7('ST', 'Mod1', 'Cancel'), 'List_plain_ST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_ST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One8('ST', 'Mod1', 'none') + '|' + One8('ST', 'Mod1', 'OK') + '|' + One8('ST', 'Mod1', 'Cancel'), 'Card_none_ST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_plain_ST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One9('ST', 'Mod1', 'none') + '|' + One9('ST', 'Mod1', 'OK') + '|' + One9('ST', 'Mod1', 'Cancel'), 'Card_plain_ST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Worksheet_none_ST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One10('ST', 'Mod1', 'none') + '|' + One10('ST', 'Mod1', 'OK') + '|' + One10('ST', 'Mod1', 'Cancel'), 'Worksheet_none_ST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_ST_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One8('ST', 'Del1', 'none') + '|' + One8('ST', 'Del1', 'OK') + '|' + One8('ST', 'Del1', 'Cancel'), 'Card_none_ST_Del1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_SRST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One6('SRST', 'Mod1', 'none') + '|' + One6('SRST', 'Mod1', 'OK') + '|' + One6('SRST', 'Mod1', 'Cancel'), 'List_none_SRST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_SRST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One7('SRST', 'Mod1', 'none') + '|' + One7('SRST', 'Mod1', 'OK') + '|' + One7('SRST', 'Mod1', 'Cancel'), 'List_plain_SRST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_SRST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/X/K/3', One8('SRST', 'Mod1', 'none') + '|' + One8('SRST', 'Mod1', 'OK') + '|' + One8('SRST', 'Mod1', 'Cancel'), 'Card_none_SRST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_plain_SRST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One9('SRST', 'Mod1', 'none') + '|' + One9('SRST', 'Mod1', 'OK') + '|' + One9('SRST', 'Mod1', 'Cancel'), 'Card_plain_SRST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Worksheet_none_SRST_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One10('SRST', 'Mod1', 'none') + '|' + One10('SRST', 'Mod1', 'OK') + '|' + One10('SRST', 'Mod1', 'Cancel'), 'Worksheet_none_SRST_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_SRST_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One8('SRST', 'Del1', 'none') + '|' + One8('SRST', 'Del1', 'OK') + '|' + One8('SRST', 'Del1', 'Cancel'), 'Card_none_SRST_Del1');
    end;

    [Test]
    [HandlerFunctions('H6')]
    procedure List_none_STSR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One6('STSR', 'Mod1', 'none') + '|' + One6('STSR', 'Mod1', 'OK') + '|' + One6('STSR', 'Mod1', 'Cancel'), 'List_none_STSR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_STSR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One7('STSR', 'Mod1', 'none') + '|' + One7('STSR', 'Mod1', 'OK') + '|' + One7('STSR', 'Mod1', 'Cancel'), 'List_plain_STSR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_STSR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/X/K/3', One8('STSR', 'Mod1', 'none') + '|' + One8('STSR', 'Mod1', 'OK') + '|' + One8('STSR', 'Mod1', 'Cancel'), 'Card_none_STSR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H9')]
    procedure Card_plain_STSR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One9('STSR', 'Mod1', 'none') + '|' + One9('STSR', 'Mod1', 'OK') + '|' + One9('STSR', 'Mod1', 'Cancel'), 'Card_plain_STSR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H10')]
    procedure Worksheet_none_STSR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One10('STSR', 'Mod1', 'none') + '|' + One10('STSR', 'Mod1', 'OK') + '|' + One10('STSR', 'Mod1', 'Cancel'), 'Worksheet_none_STSR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H8')]
    procedure Card_none_STSR_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One8('STSR', 'Del1', 'none') + '|' + One8('STSR', 'Del1', 'OK') + '|' + One8('STSR', 'Del1', 'Cancel'), 'Card_none_STSR_Del1');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure Worksheet_plain_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One11('SR', 'Mod1', 'none') + '|' + One11('SR', 'Mod1', 'OK') + '|' + One11('SR', 'Mod1', 'Cancel'), 'Worksheet_plain_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H12')]
    procedure None_none_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/X/K/3', One12('SR', 'Mod1', 'none') + '|' + One12('SR', 'Mod1', 'OK') + '|' + One12('SR', 'Mod1', 'Cancel'), 'None_none_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H13')]
    procedure None_plain_SR_Mod1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One13('SR', 'Mod1', 'none') + '|' + One13('SR', 'Mod1', 'OK') + '|' + One13('SR', 'Mod1', 'Cancel'), 'None_plain_SR_Mod1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SR_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One4('SR', 'Del1', 'none') + '|' + One4('SR', 'Del1', 'OK') + '|' + One4('SR', 'Del1', 'Cancel'), 'Card_plain_SR_Del1');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One1('SR', 'Del1', 'none') + '|' + One1('SR', 'Del1', 'OK') + '|' + One1('SR', 'Del1', 'Cancel'), 'List_none_SR_Del1');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_VL_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:////7', One4('VL', 'Del1', 'none') + '|' + One4('VL', 'Del1', 'OK') + '|' + One4('VL', 'Del1', 'Cancel'), 'Card_plain_VL_Del1');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_VL_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One1('VL', 'Del1', 'none') + '|' + One1('VL', 'Del1', 'OK') + '|' + One1('VL', 'Del1', 'Cancel'), 'List_none_VL_Del1');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Del1()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel://C//7', One2('SR', 'Del1', 'none') + '|' + One2('SR', 'Del1', 'OK') + '|' + One2('SR', 'Del1', 'Cancel'), 'List_plain_SR_Del1');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One2('SR', 'Mod2A', 'none') + '|' + One2('SR', 'Mod2A', 'OK') + '|' + One2('SR', 'Mod2A', 'Cancel'), 'List_plain_SR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/C/K/3', One1('SR', 'Mod2A', 'none') + '|' + One1('SR', 'Mod2A', 'OK') + '|' + One1('SR', 'Mod2A', 'Cancel'), 'List_none_SR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Del2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One2('SR', 'Del2A', 'none') + '|' + One2('SR', 'Del2A', 'OK') + '|' + One2('SR', 'Del2A', 'Cancel'), 'List_plain_SR_Del2A');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Del2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:A/storedA/C/K/3', One1('SR', 'Del2A', 'none') + '|' + One1('SR', 'Del2A', 'OK') + '|' + One1('SR', 'Del2A', 'Cancel'), 'List_none_SR_Del2A');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Mod2B()
    begin
        Assert.AreEqual('B>LookupCancel:B/storedB/C/K/3|B>LookupOK:B/storedB/C/K/3|B>LookupCancel:A/storedA/C/K/3', One2('SR', 'Mod2B', 'none') + '|' + One2('SR', 'Mod2B', 'OK') + '|' + One2('SR', 'Mod2B', 'Cancel'), 'List_plain_SR_Mod2B');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Mod2B()
    begin
        Assert.AreEqual('B>LookupCancel:B/storedB/C/K/3|B>LookupOK:B/storedB/C/K/3|B>LookupCancel:B/storedB/C/K/3', One1('SR', 'Mod2B', 'none') + '|' + One1('SR', 'Mod2B', 'OK') + '|' + One1('SR', 'Mod2B', 'Cancel'), 'List_none_SR_Mod2B');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_SR_Del2B()
    begin
        Assert.AreEqual('B>LookupCancel:B/storedB/C/K/3|B>LookupOK:B/storedB/C/K/3|B>LookupCancel:A/storedA/C/K/3', One2('SR', 'Del2B', 'none') + '|' + One2('SR', 'Del2B', 'OK') + '|' + One2('SR', 'Del2B', 'Cancel'), 'List_plain_SR_Del2B');
    end;

    [Test]
    [HandlerFunctions('H1')]
    procedure List_none_SR_Del2B()
    begin
        Assert.AreEqual('B>LookupCancel:B/storedB/C/K/3|B>LookupOK:B/storedB/C/K/3|B>LookupCancel:B/storedB/C/K/3', One1('SR', 'Del2B', 'none') + '|' + One1('SR', 'Del2B', 'OK') + '|' + One1('SR', 'Del2B', 'Cancel'), 'List_none_SR_Del2B');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_VL_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One2('VL', 'Mod2A', 'none') + '|' + One2('VL', 'Mod2A', 'OK') + '|' + One2('VL', 'Mod2A', 'Cancel'), 'List_plain_VL_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_VL_Del2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One2('VL', 'Del2A', 'none') + '|' + One2('VL', 'Del2A', 'OK') + '|' + One2('VL', 'Del2A', 'Cancel'), 'List_plain_VL_Del2A');
    end;

    [Test]
    [HandlerFunctions('H4')]
    procedure Card_plain_SR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One4('SR', 'Mod2A', 'none') + '|' + One4('SR', 'Mod2A', 'OK') + '|' + One4('SR', 'Mod2A', 'Cancel'), 'Card_plain_SR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H11')]
    procedure Worksheet_plain_SR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One11('SR', 'Mod2A', 'none') + '|' + One11('SR', 'Mod2A', 'OK') + '|' + One11('SR', 'Mod2A', 'Cancel'), 'Worksheet_plain_SR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H13')]
    procedure None_plain_SR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One13('SR', 'Mod2A', 'none') + '|' + One13('SR', 'Mod2A', 'OK') + '|' + One13('SR', 'Mod2A', 'Cancel'), 'None_plain_SR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_ST_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One7('ST', 'Mod2A', 'none') + '|' + One7('ST', 'Mod2A', 'OK') + '|' + One7('ST', 'Mod2A', 'Cancel'), 'List_plain_ST_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_SRST_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One7('SRST', 'Mod2A', 'none') + '|' + One7('SRST', 'Mod2A', 'OK') + '|' + One7('SRST', 'Mod2A', 'Cancel'), 'List_plain_SRST_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H7')]
    procedure List_plain_STSR_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One7('STSR', 'Mod2A', 'none') + '|' + One7('STSR', 'Mod2A', 'OK') + '|' + One7('STSR', 'Mod2A', 'Cancel'), 'List_plain_STSR_Mod2A');
    end;

    [Test]
    [HandlerFunctions('H2')]
    procedure List_plain_STAT_Mod2A()
    begin
        Assert.AreEqual('A>LookupCancel:A/storedA/C/K/3|A>LookupOK:A/storedA/C/K/3|A>LookupCancel:B/storedB/C/K/3', One2('STAT', 'Mod2A', 'none') + '|' + One2('STAT', 'Mod2A', 'OK') + '|' + One2('STAT', 'Mod2A', 'Cancel'), 'List_plain_STAT_Mod2A');
    end;

    local procedure One1(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 1";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Setter 1", Row);
            R := Row;
        end else begin
            case Form of
                'SR':
                    Pg.SetRecord(Row);
            end;
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H1(var P: TestPage "LR Setter 1")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One2(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 2";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Setter 2", Row);
            R := Row;
        end else begin
            case Form of
                'SR':
                    Pg.SetRecord(Row);
            end;
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H2(var P: TestPage "LR Setter 2")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One3(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 3";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Setter 3", Row);
            R := Row;
        end else begin
            case Form of
                'SR':
                    Pg.SetRecord(Row);
            end;
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H3(var P: TestPage "LR Setter 3")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One4(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 4";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Setter 4", Row);
            R := Row;
        end else begin
            case Form of
                'SR':
                    Pg.SetRecord(Row);
            end;
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H4(var P: TestPage "LR Setter 4")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One5(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 5";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form.StartsWith('STAT') then begin
            Ret := Page.RunModal(Page::"LR Setter 5", Row);
            R := Row;
        end else begin
            case Form of
                'SR':
                    Pg.SetRecord(Row);
            end;
            Pg.LookupMode(true);
            Ret := Pg.RunModal();
            Pg.GetRecord(R);
        end;
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H5(var P: TestPage "LR Setter 5")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One6(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 6";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form in ['ST', 'SRST', 'STSR'] then
            Row.SetRange(Grp, 'C');
        case Form of
            'ST':
                Pg.SetTableView(Row);
            'SRST':
                begin
                    Pg.SetRecord(Row);
                    Pg.SetTableView(Row);
                end;
            'STSR':
                begin
                    Pg.SetTableView(Row);
                    Pg.SetRecord(Row);
                end;
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H6(var P: TestPage "LR Setter 6")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One7(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 7";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form in ['ST', 'SRST', 'STSR'] then
            Row.SetRange(Grp, 'C');
        case Form of
            'ST':
                Pg.SetTableView(Row);
            'SRST':
                begin
                    Pg.SetRecord(Row);
                    Pg.SetTableView(Row);
                end;
            'STSR':
                begin
                    Pg.SetTableView(Row);
                    Pg.SetRecord(Row);
                end;
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H7(var P: TestPage "LR Setter 7")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One8(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 8";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form in ['ST', 'SRST', 'STSR'] then
            Row.SetRange(Grp, 'C');
        case Form of
            'ST':
                Pg.SetTableView(Row);
            'SRST':
                begin
                    Pg.SetRecord(Row);
                    Pg.SetTableView(Row);
                end;
            'STSR':
                begin
                    Pg.SetTableView(Row);
                    Pg.SetRecord(Row);
                end;
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H8(var P: TestPage "LR Setter 8")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One9(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 9";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form in ['ST', 'SRST', 'STSR'] then
            Row.SetRange(Grp, 'C');
        case Form of
            'ST':
                Pg.SetTableView(Row);
            'SRST':
                begin
                    Pg.SetRecord(Row);
                    Pg.SetTableView(Row);
                end;
            'STSR':
                begin
                    Pg.SetTableView(Row);
                    Pg.SetRecord(Row);
                end;
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H9(var P: TestPage "LR Setter 9")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One10(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 10";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        if Form in ['ST', 'SRST', 'STSR'] then
            Row.SetRange(Grp, 'C');
        case Form of
            'ST':
                Pg.SetTableView(Row);
            'SRST':
                begin
                    Pg.SetRecord(Row);
                    Pg.SetTableView(Row);
                end;
            'STSR':
                begin
                    Pg.SetTableView(Row);
                    Pg.SetRecord(Row);
                end;
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H10(var P: TestPage "LR Setter 10")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One11(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 11";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        case Form of
            'SR':
                Pg.SetRecord(Row);
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H11(var P: TestPage "LR Setter 11")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One12(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 12";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        case Form of
            'SR':
                Pg.SetRecord(Row);
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H12(var P: TestPage "LR Setter 12")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;

    local procedure One13(Form: Text; NewState: Text; DoAct: Text): Text
    var
        Row: Record "LR Row";
        R: Record "LR Row";
        Pg: Page "LR Setter 13";
        Ret: Action;
    begin
        State := NewState;
        Act := DoAct;
        Got := '';
        Data.PrepareRows(Row, R, State);
        case Form of
            'SR':
                Pg.SetRecord(Row);
        end;
        Pg.LookupMode(true);
        Ret := Pg.RunModal();
        Pg.GetRecord(R);
        exit(Got + Format(Ret) + ':' + Data.Show(R));
    end;

    [ModalPageHandler]
    procedure H13(var P: TestPage "LR Setter 13")
    begin
        Got := P.CodeF.Value() + '>';
        Data.Change(State);
        case Act of
            'OK':
                P.OK().Invoke();
            'Cancel':
                P.Cancel().Invoke();
        end;
    end;
}
