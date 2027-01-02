// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-setselectionfilter-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160), SH Trace (53001); the LT R4N tables and data codeunit of the SelectionFilterNoRowRound4*.al files
// Probe (al-runner 12054, 12055): a ListPlus lookup page whose only linked part sorts by Cust, the field its SubPageLink binds,
// and declares OnAfterGetRecord alone. The test calls Last, then an Update, then SetSelectionFilter in the part, then OK.
// Rule of this file:
//   The call is CurrPage.Update(false) of the host (M2) or of the part (M3); both give the same text. From 22 rows on the reads
//   after the Update differ between an editable and a read-only part, ascending and descending.
//   A = ascending, D = descending; E = editable, R = read-only. The name of a test says the shape, the call and the row count.
//   Measured on BC 28.5 in a standalone app.
// BC versions: 27-29

// local object: the linked part, ascending and editable
page 76936 "LT R4N 8AE P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
            action(PartUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part, ascending and read-only
page 76937 "LT R4N 8AR P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
            action(PartUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part, descending and editable
page 76938 "LT R4N 8DE P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
            action(PartUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the linked part, descending and read-only
page 76939 "LT R4N 8DR P"
{
    PageType = ListPart;
    SourceTable = "LT R4N Line";
    SourceTableView = sorting(Cust) order(descending) where(Kind = const('S'));
    Editable = false;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Note; Rec.Note) { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(PartAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pAct');
                end;
            }
            action(PartSel)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('sel');
                    Log.Add('=' + Selection());
                end;
            }
            action(PartUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('pUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No."));
    end;

    procedure Upd(Save: Boolean)
    begin
        CurrPage.Update(Save);
    end;

    procedure Selection(): Text
    var
        Sel: Record "LT R4N Line";
    begin
        CurrPage.SetSelectionFilter(Sel);
        exit(Format(Sel.Count()) + '~' + Sel.GetFilters());
    end;

    var
        Log: Codeunit "SH Trace";
}

// local object: the lookup host of the ascending editable part
page 76940 "LT R4N 8AE H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Lines.Page.Upd(false);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N 8AE P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
            action(HostUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host of the ascending read-only part
page 76941 "LT R4N 8AR H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Lines.Page.Upd(false);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N 8AR P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
            action(HostUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host of the descending editable part
page 76942 "LT R4N 8DE H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Lines.Page.Upd(false);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N 8DE P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
            action(HostUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

// local object: the lookup host of the descending read-only part
page 76943 "LT R4N 8DR H"
{
    PageType = ListPlus;
    SourceTable = "LT R4N Head";
    ApplicationArea = All;
    UsageCategory = None;
    InsertAllowed = false;
    ModifyAllowed = true;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(Options)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; Editable = false; }
                field(MenuCtl; Menu)
                {
                    ApplicationArea = All;
                    trigger OnValidate()
                    begin
                        Log.Add('hVal');
                        if Menu = 2 then
                            CurrPage.Update(false);
                        if Menu = 3 then
                            CurrPage.Lines.Page.Upd(false);
                    end;
                }
                field(Fld; Rec.Note) { ApplicationArea = All; }
                field(LinkFld; Rec."Link No.") { ApplicationArea = All; }
            }
            part(Lines; "LT R4N 8DR P")
            {
                ApplicationArea = All;
                SubPageLink = Cust = field("Link No.");
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(HostAct)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hAct');
                end;
            }
            action(HostUpd)
            {
                ApplicationArea = All;
                trigger OnAction()
                begin
                    Log.Add('hUpd');
                    CurrPage.Update(false);
                end;
            }
        }
    }

    procedure SelText(): Text
    begin
        exit(CurrPage.Lines.Page.Selection());
    end;

    procedure GetText(): Text
    var
        Line: Record "LT R4N Line";
    begin
        CurrPage.Lines.Page.GetRecord(Line);
        exit(Format(Line.Cust) + '/' + Line.Doc + '/' + Format(Line."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
        Menu: Integer;
}

codeunit 76035 "SFR8 Only Part Update Tests"
{
    Subtype = Test;

    var
        Log: Codeunit "SH Trace";
        Obs: Text;
        Call: Integer;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_2()
    begin
        Check(RunAE(2, 2), StrSubstNo(Asc2(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_3()
    begin
        Check(RunAE(3, 2), StrSubstNo(Asc3(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_10()
    begin
        Check(RunAE(10, 2), StrSubstNo(Asc10(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_19()
    begin
        Check(RunAE(19, 2), StrSubstNo(Asc19(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_20()
    begin
        Check(RunAE(20, 2), StrSubstNo(Asc20(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_21()
    begin
        Check(RunAE(21, 2), StrSubstNo(Asc21(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M2_OK_45()
    begin
        Check(RunAE(45, 2), StrSubstNo(AscE45(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_2()
    begin
        Check(RunAE(2, 3), StrSubstNo(Asc2(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_3()
    begin
        Check(RunAE(3, 3), StrSubstNo(Asc3(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_10()
    begin
        Check(RunAE(10, 3), StrSubstNo(Asc10(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_19()
    begin
        Check(RunAE(19, 3), StrSubstNo(Asc19(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_20()
    begin
        Check(RunAE(20, 3), StrSubstNo(Asc20(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_21()
    begin
        Check(RunAE(21, 3), StrSubstNo(Asc21(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_22()
    begin
        Check(RunAE(22, 3), 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22] M3[hVal R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R22 R2 R1] SEL[R22 R22 sel =1~Doc: S1, Line No.: 22 R22 R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R22 R2 R1] OK[R22] result=LookupOK after[] sel{1~Doc: S1, Line No.: 22} get{1/S1/22} sellog[] saved=1/0/0');
    end;

    [Test]
    [HandlerFunctions('HandlerAE')]
    procedure R8_AE_M3_OK_45()
    begin
        Check(RunAE(45, 3), StrSubstNo(AscE45(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_2()
    begin
        Check(RunAR(2, 2), StrSubstNo(Asc2(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_3()
    begin
        Check(RunAR(3, 2), StrSubstNo(Asc3(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_10()
    begin
        Check(RunAR(10, 2), StrSubstNo(Asc10(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_19()
    begin
        Check(RunAR(19, 2), StrSubstNo(Asc19(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_20()
    begin
        Check(RunAR(20, 2), StrSubstNo(Asc20(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_21()
    begin
        Check(RunAR(21, 2), StrSubstNo(Asc21(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M2_OK_45()
    begin
        Check(RunAR(45, 2), StrSubstNo(AscR45(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_2()
    begin
        Check(RunAR(2, 3), StrSubstNo(Asc2(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_3()
    begin
        Check(RunAR(3, 3), StrSubstNo(Asc3(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_10()
    begin
        Check(RunAR(10, 3), StrSubstNo(Asc10(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_19()
    begin
        Check(RunAR(19, 3), StrSubstNo(Asc19(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_20()
    begin
        Check(RunAR(20, 3), StrSubstNo(Asc20(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_21()
    begin
        Check(RunAR(21, 3), StrSubstNo(Asc21(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_22()
    begin
        Check(RunAR(22, 3), 'open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22] M3[hVal R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2] SEL[R22 R22 sel =1~Doc: S1, Line No.: 22 R22 R22 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2] OK[R22] result=LookupOK after[] sel{1~Doc: S1, Line No.: 22} get{1/S1/22} sellog[] saved=1/0/0');
    end;

    [Test]
    [HandlerFunctions('HandlerAR')]
    procedure R8_AR_M3_OK_45()
    begin
        Check(RunAR(45, 3), StrSubstNo(AscR45(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_2()
    begin
        Check(RunDE(2, 2), StrSubstNo(Desc2(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_3()
    begin
        Check(RunDE(3, 2), StrSubstNo(Desc3(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_10()
    begin
        Check(RunDE(10, 2), StrSubstNo(Desc10(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_19()
    begin
        Check(RunDE(19, 2), StrSubstNo(Desc19(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_20()
    begin
        Check(RunDE(20, 2), StrSubstNo(Desc20(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_21()
    begin
        Check(RunDE(21, 2), StrSubstNo(Desc21(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M2_OK_45()
    begin
        Check(RunDE(45, 2), StrSubstNo(DescE45(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_2()
    begin
        Check(RunDE(2, 3), StrSubstNo(Desc2(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_3()
    begin
        Check(RunDE(3, 3), StrSubstNo(Desc3(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_10()
    begin
        Check(RunDE(10, 3), StrSubstNo(Desc10(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_19()
    begin
        Check(RunDE(19, 3), StrSubstNo(Desc19(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_20()
    begin
        Check(RunDE(20, 3), StrSubstNo(Desc20(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_21()
    begin
        Check(RunDE(21, 3), StrSubstNo(Desc21(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_22()
    begin
        Check(RunDE(22, 3), 'open[R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22] LAST=1[R3 R2 R1] M3[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R1 R21 R22] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R1 R21 R22] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    [Test]
    [HandlerFunctions('HandlerDE')]
    procedure R8_DE_M3_OK_45()
    begin
        Check(RunDE(45, 3), StrSubstNo(DescE45(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_2()
    begin
        Check(RunDR(2, 2), StrSubstNo(Desc2(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_3()
    begin
        Check(RunDR(3, 2), StrSubstNo(Desc3(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_10()
    begin
        Check(RunDR(10, 2), StrSubstNo(Desc10(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_19()
    begin
        Check(RunDR(19, 2), StrSubstNo(Desc19(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_20()
    begin
        Check(RunDR(20, 2), StrSubstNo(Desc20(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_21()
    begin
        Check(RunDR(21, 2), StrSubstNo(Desc21(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M2_OK_45()
    begin
        Check(RunDR(45, 2), StrSubstNo(DescR45(), 'M2'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_2()
    begin
        Check(RunDR(2, 3), StrSubstNo(Desc2(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_3()
    begin
        Check(RunDR(3, 3), StrSubstNo(Desc3(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_10()
    begin
        Check(RunDR(10, 3), StrSubstNo(Desc10(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_19()
    begin
        Check(RunDR(19, 3), StrSubstNo(Desc19(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_20()
    begin
        Check(RunDR(20, 3), StrSubstNo(Desc20(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_21()
    begin
        Check(RunDR(21, 3), StrSubstNo(Desc21(), 'M3'));
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_22()
    begin
        Check(RunDR(22, 3), 'open[R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R22] LAST=1[R3 R2 R1] M3[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    [Test]
    [HandlerFunctions('HandlerDR')]
    procedure R8_DR_M3_OK_45()
    begin
        Check(RunDR(45, 3), StrSubstNo(DescR45(), 'M3'));
    end;

    local procedure Check(Actual: Text; Expected: Text)
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('cell', Actual);
        Observer.Expect('cell', Expected);
        Observer.Verify();
    end;

    // The measured text of one cell; %1 is the call, M2 or M3. Editable and read-only parts share it up to 21 rows.
    local procedure Asc2(): Text
    begin
        exit('open[R1 R2 R1] LAST=1[] %1[hVal R2 R2 R1] SEL[R2 R2 sel =1~Doc: S1, Line No.: 2 R2 R2 R2 R1] OK[R2] result=LookupOK after[] sel{1~Doc: S1, Line No.: 2} get{1/S1/2} sellog[] saved=1/0/0');
    end;

    local procedure Asc3(): Text
    begin
        exit('open[R1 R2 R3 R1] LAST=1[] %1[hVal R3 R3 R2 R1] SEL[R3 R3 sel =1~Doc: S1, Line No.: 3 R3 R3 R3 R2 R1] OK[R3] result=LookupOK after[] sel{1~Doc: S1, Line No.: 3} get{1/S1/3} sellog[] saved=1/0/0');
    end;

    local procedure Asc10(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R1] LAST=1[] %1[hVal R10 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] SEL[R10 R10 sel =1~Doc: S1, Line No.: 10 R10 R10 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] OK[R10] result=LookupOK after[] sel{1~Doc: S1, Line No.: 10} get{1/S1/10} sellog[] saved=1/0/0');
    end;

    local procedure Asc19(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R1] LAST=1[] %1[hVal R19 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] SEL[R19 R19 sel =1~Doc: S1, Line No.: 19 R19 R19 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] OK[R19] result=LookupOK after[] sel{1~Doc: S1, Line No.: 19} get{1/S1/19} sellog[] saved=1/0/0');
    end;

    local procedure Asc20(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[] %1[hVal R20 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] SEL[R20 R20 sel =1~Doc: S1, Line No.: 20 R20 R20 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] OK[R20] result=LookupOK after[] sel{1~Doc: S1, Line No.: 20} get{1/S1/20} sellog[] saved=1/0/0');
    end;

    local procedure Asc21(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21] %1[hVal R21 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] SEL[R21 R21 sel =1~Doc: S1, Line No.: 21 R21 R21 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] OK[R21] result=LookupOK after[] sel{1~Doc: S1, Line No.: 21} get{1/S1/21} sellog[] saved=1/0/0');
    end;

    local procedure AscE45(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22 R23 R24 R25 R26 R27 R28 R29 R30 R31 R32 R33 R34 R35 R36 R37 R38 R39 R40 R41 R42 R43 R44 R45] %1[hVal R45 R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R25 R45 R25 R24 R23 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R45 R5 R4 R3 R2 R1] SEL[R45 R45 sel =1~Doc: S1, Line No.: 45 R45 R45 R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R25 R45 R25 R24 R23 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R45 R5 R4 R3 R2 R1] OK[R45] result=LookupOK after[] sel{1~Doc: S1, Line No.: 45} get{1/S1/45} sellog[] saved=1/0/0');
    end;

    local procedure AscR45(): Text
    begin
        exit('open[R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R1] LAST=1[R20 R21 R22 R23 R24 R25 R26 R27 R28 R29 R30 R31 R32 R33 R34 R35 R36 R37 R38 R39 R40 R41 R42 R43 R44 R45] %1[hVal R45 R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R25] SEL[R45 R45 sel =1~Doc: S1, Line No.: 45 R45 R45 R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R25] OK[R45] result=LookupOK after[] sel{1~Doc: S1, Line No.: 45} get{1/S1/45} sellog[] saved=1/0/0');
    end;

    local procedure Desc2(): Text
    begin
        exit('open[R2 R1 R2] LAST=1[] %1[hVal R1 R1 R2] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Desc3(): Text
    begin
        exit('open[R3 R2 R1 R3] LAST=1[] %1[hVal R1 R1 R2 R3] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Desc10(): Text
    begin
        exit('open[R10 R9 R8 R7 R6 R5 R4 R3 R2 R1 R10] LAST=1[] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Desc19(): Text
    begin
        exit('open[R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1 R19] LAST=1[] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Desc20(): Text
    begin
        exit('open[R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1 R20] LAST=1[] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Desc21(): Text
    begin
        exit('open[R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R21] LAST=1[R2 R1] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure DescE45(): Text
    begin
        exit('open[R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R45] LAST=1[R26 R25 R24 R23 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R1 R21 R22 R23 R24 R25 R26 R27 R28 R29 R30 R31 R32 R33 R34 R35 R36 R37 R38 R39 R40 R41 R1 R41 R42 R43 R44 R45] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21 R1 R21 R22 R23 R24 R25 R26 R27 R28 R29 R30 R31 R32 R33 R34 R35 R36 R37 R38 R39 R40 R41 R1 R41 R42 R43 R44 R45] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure DescR45(): Text
    begin
        exit('open[R45 R44 R43 R42 R41 R40 R39 R38 R37 R36 R35 R34 R33 R32 R31 R30 R29 R28 R27 R26 R45] LAST=1[R26 R25 R24 R23 R22 R21 R20 R19 R18 R17 R16 R15 R14 R13 R12 R11 R10 R9 R8 R7 R6 R5 R4 R3 R2 R1] %1[hVal R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] SEL[R1 R1 sel =1~Doc: S1, Line No.: 1 R1 R1 R1 R2 R3 R4 R5 R6 R7 R8 R9 R10 R11 R12 R13 R14 R15 R16 R17 R18 R19 R20 R21] OK[R1] result=LookupOK after[] sel{1~Doc: S1, Line No.: 1} get{1/S1/1} sellog[] saved=1/0/0');
    end;

    local procedure Start(Rows: Integer; MenuValue: Integer; var Row: Record "LT R4N Head")
    var
        Data: Codeunit "LT R4N Data";
    begin
        Call := MenuValue;
        Data.Fill(Rows);
        Log.Reset();
        Log.SetSeparator(' ', true);
        Clear(Obs);
        Row.Get(1);
    end;

    local procedure Finish(Result: Action; SelOk: Boolean; Sel: Text; GetOk: Boolean; Got: Text): Text
    var
        Data: Codeunit "LT R4N Data";
    begin
        if SelOk then
            Sel := 'sel{' + Sel + '} '
        else
            Sel := 'sel!{' + GetLastErrorText() + '} ';
        if GetOk then
            Got := 'get{' + Got + '} '
        else
            Got := 'get!{' + GetLastErrorText() + '} ';
        ClearLastError();
        exit(Obs + Sel + Got + 'sellog[' + Log.Take() + '] saved=' + Data.Saved());
    end;

    local procedure Step(Name: Text)
    begin
        Obs += Name + '[' + Log.Take() + '] ';
    end;

    local procedure RunAE(Rows: Integer; MenuValue: Integer): Text
    var
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 8AE H";
        Result: Action;
        Sel: Text;
        Got: Text;
        SelOk: Boolean;
        GetOk: Boolean;
    begin
        Start(Rows, MenuValue, Row);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' ';
        Obs += 'after[' + Log.Take() + '] ';
        SelOk := TrySelAE(Host, Sel);
        GetOk := TryGetAE(Host, Got);
        exit(Finish(Result, SelOk, Sel, GetOk, Got));
    end;

    [TryFunction]
    local procedure TrySelAE(var Host: Page "LT R4N 8AE H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetAE(var Host: Page "LT R4N 8AE H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    [ModalPageHandler]
    procedure HandlerAE(var Host: TestPage "LT R4N 8AE H")
    var
        Res: Text;
    begin
        Step('open');
        Res := Format(Host.Lines.Last(), 0, 2);
        Step('LAST=' + Res);
        Host.MenuCtl.SetValue(Call);
        Step('M' + Format(Call));
        Host.Lines.PartSel.Invoke();
        Step('SEL');
        Host.OK().Invoke();
        Step('OK');
    end;

    local procedure RunAR(Rows: Integer; MenuValue: Integer): Text
    var
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 8AR H";
        Result: Action;
        Sel: Text;
        Got: Text;
        SelOk: Boolean;
        GetOk: Boolean;
    begin
        Start(Rows, MenuValue, Row);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' ';
        Obs += 'after[' + Log.Take() + '] ';
        SelOk := TrySelAR(Host, Sel);
        GetOk := TryGetAR(Host, Got);
        exit(Finish(Result, SelOk, Sel, GetOk, Got));
    end;

    [TryFunction]
    local procedure TrySelAR(var Host: Page "LT R4N 8AR H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetAR(var Host: Page "LT R4N 8AR H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    [ModalPageHandler]
    procedure HandlerAR(var Host: TestPage "LT R4N 8AR H")
    var
        Res: Text;
    begin
        Step('open');
        Res := Format(Host.Lines.Last(), 0, 2);
        Step('LAST=' + Res);
        Host.MenuCtl.SetValue(Call);
        Step('M' + Format(Call));
        Host.Lines.PartSel.Invoke();
        Step('SEL');
        Host.OK().Invoke();
        Step('OK');
    end;

    local procedure RunDE(Rows: Integer; MenuValue: Integer): Text
    var
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 8DE H";
        Result: Action;
        Sel: Text;
        Got: Text;
        SelOk: Boolean;
        GetOk: Boolean;
    begin
        Start(Rows, MenuValue, Row);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' ';
        Obs += 'after[' + Log.Take() + '] ';
        SelOk := TrySelDE(Host, Sel);
        GetOk := TryGetDE(Host, Got);
        exit(Finish(Result, SelOk, Sel, GetOk, Got));
    end;

    [TryFunction]
    local procedure TrySelDE(var Host: Page "LT R4N 8DE H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDE(var Host: Page "LT R4N 8DE H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    [ModalPageHandler]
    procedure HandlerDE(var Host: TestPage "LT R4N 8DE H")
    var
        Res: Text;
    begin
        Step('open');
        Res := Format(Host.Lines.Last(), 0, 2);
        Step('LAST=' + Res);
        Host.MenuCtl.SetValue(Call);
        Step('M' + Format(Call));
        Host.Lines.PartSel.Invoke();
        Step('SEL');
        Host.OK().Invoke();
        Step('OK');
    end;

    local procedure RunDR(Rows: Integer; MenuValue: Integer): Text
    var
        Row: Record "LT R4N Head";
        Host: Page "LT R4N 8DR H";
        Result: Action;
        Sel: Text;
        Got: Text;
        SelOk: Boolean;
        GetOk: Boolean;
    begin
        Start(Rows, MenuValue, Row);
        Host.SetRecord(Row);
        Host.LookupMode(true);
        Result := Host.RunModal();
        Obs += 'result=' + Format(Result, 0, 9) + ' ';
        Obs += 'after[' + Log.Take() + '] ';
        SelOk := TrySelDR(Host, Sel);
        GetOk := TryGetDR(Host, Got);
        exit(Finish(Result, SelOk, Sel, GetOk, Got));
    end;

    [TryFunction]
    local procedure TrySelDR(var Host: Page "LT R4N 8DR H"; var Value: Text)
    begin
        Value := Host.SelText();
    end;

    [TryFunction]
    local procedure TryGetDR(var Host: Page "LT R4N 8DR H"; var Value: Text)
    begin
        Value := Host.GetText();
    end;

    [ModalPageHandler]
    procedure HandlerDR(var Host: TestPage "LT R4N 8DR H")
    var
        Res: Text;
    begin
        Step('open');
        Res := Format(Host.Lines.Last(), 0, 2);
        Step('LAST=' + Res);
        Host.MenuCtl.SetValue(Call);
        Step('M' + Format(Call));
        Host.Lines.PartSel.Invoke();
        Step('SEL');
        Host.OK().Invoke();
        Step('OK');
    end;
}
