// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-editable-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test (page type, properties, triggers and extensions are what each row measures), their
//   table and launcher pages; the tests commit.
// Probe (al-runner issues 10768, 10770, 10776): what a page shows and allows in each way of opening it.
// Axes: open route (OpenNew, OpenEdit, OpenView, Run, RunModal, RunPageMode = Create/Edit) x page type x
//   Editable/ModifyAllowed/InsertAllowed, captions and data captions, CurrPage.Editable in OnInit/OnOpenPage,
//   RunPageView/RunPageLink/SourceTableView, and a second Run of one Page variable.
// Each row is one Assert: pe = TestPage.Editable, no = "No.", nameE/noteE = Editable of the Name field and of the field bound
// to a page variable, cap = Caption, rows = records in the table. Measured on BC 28.5.
// No handler name here starts with another name of the same HandlerFunctions list: with 'H_List,H_Doc,H_ListPlus' BC 28.5
// passed all three rows' Asserts, then failed the test with "The following UI handlers were not executed: lus".

table 75005 "PAG OMb Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
page 75079 "PAG OMb Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75080 "PAG OMb List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75081 "PAG OMb Doc"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75082 "PAG OMb Plus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75083 "PAG OMb Wksh"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75084 "PAG OMb Dlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75085 "PAG OMb Nav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75086 "PAG OMb PlusRo"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75087 "PAG OMb PlusMod"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75088 "PAG OMb PlusFld"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    DataCaptionFields = Name;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75089 "PAG OMb PlusExpr"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    DataCaptionExpression = Rec.Name;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75090 "PAG OMb NavFld"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    DataCaptionFields = Name;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75091 "PAG OMb NavExpr"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    DataCaptionExpression = Rec.Name;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75092 "PAG OMb NavGiven"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Caption = 'Given';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75093 "PAG OMb DlgExpr"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    DataCaptionExpression = Rec.Name;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75094 "PAG OMb RoCard"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75095 "PAG OMb RoList"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75096 "PAG OMb RoDoc"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75097 "PAG OMb RoPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75098 "PAG OMb RoWksh"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75099 "PAG OMb RoDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75100 "PAG OMb RoNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75101 "PAG OMb Off"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75102 "PAG OMb OffIns"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75103 "PAG OMb OffInit"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnInit() begin CurrPage.Editable(false); end;
}
page 75104 "PAG OMb OffInitIns"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnInit() begin CurrPage.Editable(false); end;
}
page 75105 "PAG OMb OffList"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75108 "PAG OMb OffDoc"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75109 "PAG OMb OffPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75110 "PAG OMb OffDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75111 "PAG OMb OnOn"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;
    trigger OnOpenPage() begin CurrPage.Editable(true); end;
}
page 75112 "PAG OMb VIns"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75113 "PAG OMb VPlain"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75114 "PAG OMb VSrc"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false; SourceTableView = order(descending);
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75116 "PAG OMb VList"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; } field(NameF; Rec.Name) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }  } } }
    var
        Note: Text[30];
        Opens: Integer;

}
page 75117 "PAG OMb Launch"
{
    PageType = Card;
    ApplicationArea = All;
    actions { area(Processing) { action(ACard) { ApplicationArea = All; RunObject = page "PAG OMb Card"; RunPageMode = Create; }
action(AList) { ApplicationArea = All; RunObject = page "PAG OMb List"; RunPageMode = Create; }
action(ADoc) { ApplicationArea = All; RunObject = page "PAG OMb Doc"; RunPageMode = Create; }
action(APlus) { ApplicationArea = All; RunObject = page "PAG OMb Plus"; RunPageMode = Create; }
action(AWksh) { ApplicationArea = All; RunObject = page "PAG OMb Wksh"; RunPageMode = Create; }
action(ADlg) { ApplicationArea = All; RunObject = page "PAG OMb Dlg"; RunPageMode = Create; }
action(ANav) { ApplicationArea = All; RunObject = page "PAG OMb Nav"; RunPageMode = Create; }
action(AOff) { ApplicationArea = All; RunObject = page "PAG OMb Off"; RunPageMode = Create; }
action(AOffIns) { ApplicationArea = All; RunObject = page "PAG OMb OffIns"; RunPageMode = Create; }
action(AOffInit) { ApplicationArea = All; RunObject = page "PAG OMb OffInit"; RunPageMode = Create; }
action(AOffInitEd) { ApplicationArea = All; RunObject = page "PAG OMb OffInit"; RunPageMode = Edit; }
action(AOffInitIns) { ApplicationArea = All; RunObject = page "PAG OMb OffInitIns"; RunPageMode = Create; }
action(AOffInitInsEd) { ApplicationArea = All; RunObject = page "PAG OMb OffInitIns"; RunPageMode = Edit; }
action(AOffList) { ApplicationArea = All; RunObject = page "PAG OMb OffList"; RunPageMode = Create; }
action(AOffDoc) { ApplicationArea = All; RunObject = page "PAG OMb OffDoc"; RunPageMode = Create; }
action(AOffPlus) { ApplicationArea = All; RunObject = page "PAG OMb OffPlus"; RunPageMode = Create; }
action(AOffDlg) { ApplicationArea = All; RunObject = page "PAG OMb OffDlg"; RunPageMode = Create; }
action(AOnOn) { ApplicationArea = All; RunObject = page "PAG OMb OnOn"; RunPageMode = Create; }
action(AVOrder) { ApplicationArea = All; RunObject = page "PAG OMb VIns"; RunPageMode = Create; RunPageView = order(descending); }
action(AVWhere) { ApplicationArea = All; RunObject = page "PAG OMb VIns"; RunPageMode = Create; RunPageView = where(Name = const('Second')); }
action(AVBoth) { ApplicationArea = All; RunObject = page "PAG OMb VIns"; RunPageMode = Create; RunPageView = order(descending) where(Name = filter('First|Second')); }
action(AVLink) { ApplicationArea = All; RunObject = page "PAG OMb VIns"; RunPageMode = Create; RunPageLink = Name = const('Second'); }
action(AVEdit) { ApplicationArea = All; RunObject = page "PAG OMb VIns"; RunPageMode = Edit; RunPageView = order(descending); }
action(AVPlainOrder) { ApplicationArea = All; RunObject = page "PAG OMb VPlain"; RunPageMode = Create; RunPageView = order(descending); }
action(AVPlainWhere) { ApplicationArea = All; RunObject = page "PAG OMb VPlain"; RunPageMode = Create; RunPageView = where(Name = const('Second')); }
action(AVSrcCr) { ApplicationArea = All; RunObject = page "PAG OMb VSrc"; RunPageMode = Create; }
action(AVListOrder) { ApplicationArea = All; RunObject = page "PAG OMb VList"; RunPageMode = Create; RunPageView = order(descending); } } }
}
page 75118 "PAG OMb Keep"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMb Row";
    layout { area(Content) { field(OpensF; Opens) { ApplicationArea = All; } field(NoteF; Note) { ApplicationArea = All; }
        field("No."; Rec."No.") { ApplicationArea = All; } } }
    var
        Note: Text[30];
        Opens: Integer;

    trigger OnOpenPage()
    begin
        Opens += 1;
    end;

    procedure GetState(): Text
    begin
        exit(Format(Opens) + '/' + Note);
    end;

    procedure SetNote(V: Text)
    begin
        Note := CopyStr(V, 1, 30);
    end;
}
codeunit 75001 "PAG OMb ByPageType"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

        Saw: Text;
        Row: Record "PAG OMb Row";

    [Test]
    [HandlerFunctions('H_Card,H_List,H_Doc,H_Plus,H_Wksh,HM_Dlg,HM_Nav')]
    procedure OpenModes_EditableCaptionAndRecord_ByPageType()
    begin
        Row_OpenNew_Card();
        Row_OpenEdit_Card();
        Row_OpenView_Card();
        Row_Run_Card();
        Row_OpenNew_List();
        Row_OpenEdit_List();
        Row_OpenView_List();
        Row_Run_List();
        Row_OpenNew_Doc();
        Row_OpenEdit_Doc();
        Row_OpenView_Doc();
        Row_Run_Doc();
        Row_OpenNew_Plus();
        Row_OpenEdit_Plus();
        Row_OpenView_Plus();
        Row_Run_Plus();
        Row_OpenEdit_Wksh();
        Row_OpenView_Wksh();
        Row_Run_Wksh();
        Row_OpenNew_Dlg();
        Row_OpenEdit_Dlg();
        Row_OpenView_Dlg();
        Row_Run_Dlg();
        Row_OpenNew_Nav();
        Row_OpenEdit_Nav();
        Row_OpenView_Nav();
        Row_Run_Nav();
    end;

    [Test]
    procedure OpenModes_ListPlusNavigatePageAndDialog_PropertiesAndCaptions()
    begin
        Row_OpenNew_PlusRo();
        Row_OpenEdit_PlusRo();
        Row_OpenView_PlusRo();
        Row_OpenNew_PlusMod();
        Row_OpenEdit_PlusMod();
        Row_OpenView_PlusMod();
        Row_OpenNew_PlusFld();
        Row_OpenEdit_PlusFld();
        Row_OpenView_PlusFld();
        Row_OpenNew_PlusExpr();
        Row_OpenEdit_PlusExpr();
        Row_OpenView_PlusExpr();
        Row_OpenNew_NavFld();
        Row_OpenEdit_NavFld();
        Row_OpenView_NavFld();
        Row_OpenNew_NavExpr();
        Row_OpenEdit_NavExpr();
        Row_OpenView_NavExpr();
        Row_OpenNew_NavGiven();
        Row_OpenEdit_NavGiven();
        Row_OpenView_NavGiven();
        Row_OpenNew_DlgExpr();
        Row_OpenEdit_DlgExpr();
        Row_OpenView_DlgExpr();
    end;

    [Test]
    [HandlerFunctions('H_RoCard,H_RoList,H_RoDoc,H_RoPlus,H_RoWksh,HM_RoDlg,HM_RoNav')]
    procedure OpenModes_EditableFalsePage_ByPageType()
    begin
        Row_OpenEdit_RoCard();
        Row_Run_RoCard();
        Row_OpenEdit_RoList();
        Row_Run_RoList();
        Row_OpenEdit_RoDoc();
        Row_Run_RoDoc();
        Row_OpenEdit_RoPlus();
        Row_Run_RoPlus();
        Row_OpenEdit_RoWksh();
        Row_Run_RoWksh();
        Row_OpenEdit_RoDlg();
        Row_Run_RoDlg();
        Row_OpenEdit_RoNav();
        Row_Run_RoNav();
    end;

    [Test]
    procedure OpenModes_CurrPageEditableFalseInOnInitOrOnOpenPage()
    begin
        Row_OpenNew_Off();
        Row_OpenEdit_Off();
        Row_OpenNew_OffIns();
        Row_OpenEdit_OffIns();
        Row_OpenNew_OffInit();
        Row_OpenEdit_OffInit();
        Row_OpenNew_OffInitIns();
        Row_OpenEdit_OffInitIns();
    end;

    [Test]
    [HandlerFunctions('HC_Dlg,HC_Nav')]
    procedure RunPageModeCreate_NewRecordByPageType()
    begin
        Row_Cr_List();
        Row_Cr_Doc();
        Row_Cr_Plus();
        Row_Cr_Dlg();
        Row_Cr_Nav();
    end;

    [Test]
    [HandlerFunctions('HC_OffDlg')]
    procedure RunPageModeCreate_WithCurrPageEditableInTriggers()
    begin
        Row_Cr_Off();
        Row_Cr_OffIns();
        Row_Cr_OffInit();
        Row_Cr_OffInitEd();
        Row_Cr_OffInitIns();
        Row_Cr_OffInitInsEd();
        Row_Cr_OffList();
        Row_Cr_OffDoc();
        Row_Cr_OffPlus();
        Row_Cr_OffDlg();
        Row_Cr_OnOn();
    end;

    [Test]
    procedure RunPageModeCreate_WithRunPageViewSourceTableViewAndLink()
    begin
        Row_Cr_VOrder();
        Row_Cr_VWhere();
        Row_Cr_VBoth();
        Row_Cr_VLink();
        Row_Cr_VEdit();
        Row_Cr_VPlainOrder();
        Row_Cr_VPlainWhere();
        Row_Cr_VSrcCr();
        Row_Cr_VListOrder();
    end;

    [Test]
    [HandlerFunctions('H_Keep,HM_Keep')]
    procedure PageVariable_SecondRun_KeepsWhichPageState()
    begin
        Row_Keep_Run2();
        Row_Keep_Modal2();
        Row_Keep_Trap2();
        Row_Keep_Rec2();
    end;

    local procedure Row_OpenNew_Card()
    var
        P: TestPage "PAG OMb Card";
    begin
        Init();
        if not TryOpenNew_Card(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb Card;pe=Yes;no=;nameE=Yes;noteE=Yes;capSet=New - PAG OMb Card;rows=3;', Saw, 'OpenNew_Card');
    end;

    local procedure Row_OpenEdit_Card()
    var
        P: TestPage "PAG OMb Card";
    begin
        Init();
        if not TryOpenEdit_Card(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Card - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Card');
    end;

    local procedure Row_OpenView_Card()
    var
        P: TestPage "PAG OMb Card";
    begin
        Init();
        if not TryOpenView_Card(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Card - R1;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_Card');
    end;

    local procedure Row_Run_Card()
    var
        Pg: Page "PAG OMb Card";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb Card - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Card');
    end;

    local procedure Row_OpenNew_List()
    var
        P: TestPage "PAG OMb List";
    begin
        Init();
        if not TryOpenNew_List(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb List;pe=Yes;no=;nameE=Yes;noteE=Yes;capSet=New - PAG OMb List;rows=3;', Saw, 'OpenNew_List');
    end;

    local procedure Row_OpenEdit_List()
    var
        P: TestPage "PAG OMb List";
    begin
        Init();
        if not TryOpenEdit_List(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb List;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_List');
    end;

    local procedure Row_OpenView_List()
    var
        P: TestPage "PAG OMb List";
    begin
        Init();
        if not TryOpenView_List(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb List;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_List');
    end;

    local procedure Row_Run_List()
    var
        Pg: Page "PAG OMb List";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb List;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_List');
    end;

    local procedure Row_OpenNew_Doc()
    var
        P: TestPage "PAG OMb Doc";
    begin
        Init();
        if not TryOpenNew_Doc(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb Doc;pe=Yes;no=;nameE=Yes;noteE=Yes;capSet=New - PAG OMb Doc;rows=3;', Saw, 'OpenNew_Doc');
    end;

    local procedure Row_OpenEdit_Doc()
    var
        P: TestPage "PAG OMb Doc";
    begin
        Init();
        if not TryOpenEdit_Doc(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Doc - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Doc');
    end;

    local procedure Row_OpenView_Doc()
    var
        P: TestPage "PAG OMb Doc";
    begin
        Init();
        if not TryOpenView_Doc(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Doc - R1;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_Doc');
    end;

    local procedure Row_Run_Doc()
    var
        Pg: Page "PAG OMb Doc";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb Doc - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Doc');
    end;

    local procedure Row_OpenNew_Plus()
    var
        P: TestPage "PAG OMb Plus";
    begin
        Init();
        if not TryOpenNew_Plus(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb Plus;pe=Yes;no=;nameE=Yes;noteE=Yes;capSet=New - PAG OMb Plus;rows=3;', Saw, 'OpenNew_Plus');
    end;

    local procedure Row_OpenEdit_Plus()
    var
        P: TestPage "PAG OMb Plus";
    begin
        Init();
        if not TryOpenEdit_Plus(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Plus - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Plus');
    end;

    local procedure Row_OpenView_Plus()
    var
        P: TestPage "PAG OMb Plus";
    begin
        Init();
        if not TryOpenView_Plus(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Plus - R1;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_Plus');
    end;

    local procedure Row_Run_Plus()
    var
        Pg: Page "PAG OMb Plus";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb Plus - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Plus');
    end;

    local procedure Row_OpenEdit_Wksh()
    var
        P: TestPage "PAG OMb Wksh";
    begin
        Init();
        if not TryOpenEdit_Wksh(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Wksh;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Wksh');
    end;

    local procedure Row_OpenView_Wksh()
    var
        P: TestPage "PAG OMb Wksh";
    begin
        Init();
        if not TryOpenView_Wksh(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Wksh;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_Wksh');
    end;

    local procedure Row_Run_Wksh()
    var
        Pg: Page "PAG OMb Wksh";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb Wksh;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Wksh');
    end;

    local procedure Row_OpenNew_Dlg()
    var
        P: TestPage "PAG OMb Dlg";
    begin
        Init();
        if not TryOpenNew_Dlg(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb Dlg - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;capSet=PAG OMb Dlg - R1;rows=2;', Saw, 'OpenNew_Dlg');
    end;

    local procedure Row_OpenEdit_Dlg()
    var
        P: TestPage "PAG OMb Dlg";
    begin
        Init();
        if not TryOpenEdit_Dlg(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Dlg - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Dlg');
    end;

    local procedure Row_OpenView_Dlg()
    var
        P: TestPage "PAG OMb Dlg";
    begin
        Init();
        if not TryOpenView_Dlg(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Dlg - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_Dlg');
    end;

    local procedure Row_Run_Dlg()
    var
        Pg: Page "PAG OMb Dlg";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('cap=PAG OMb Dlg - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Dlg');
    end;

    local procedure Row_OpenNew_Nav()
    var
        P: TestPage "PAG OMb Nav";
    begin
        Init();
        if not TryOpenNew_Nav(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  P."No.".SetValue('R3'); P.NameF.SetValue('Third'); S('capSet', P.Caption()); P.Close(); S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb Nav;pe=Yes;no=R1;nameE=Yes;noteE=Yes;capSet=PAG OMb Nav;rows=2;', Saw, 'OpenNew_Nav');
    end;

    local procedure Row_OpenEdit_Nav()
    var
        P: TestPage "PAG OMb Nav";
    begin
        Init();
        if not TryOpenEdit_Nav(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Nav;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_Nav');
    end;

    local procedure Row_OpenView_Nav()
    var
        P: TestPage "PAG OMb Nav";
    begin
        Init();
        if not TryOpenView_Nav(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Nav;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_Nav');
    end;

    local procedure Row_Run_Nav()
    var
        Pg: Page "PAG OMb Nav";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('cap=PAG OMb Nav;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Run_Nav');
    end;

    local procedure Row_OpenNew_PlusRo()
    var
        P: TestPage "PAG OMb PlusRo";
    begin
        Init();
        if not TryOpenNew_PlusRo(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb PlusRo - R1;pe=No;no=R1;nameE=No;noteE=No;rows=2;', Saw, 'OpenNew_PlusRo');
    end;

    local procedure Row_OpenEdit_PlusRo()
    var
        P: TestPage "PAG OMb PlusRo";
    begin
        Init();
        if not TryOpenEdit_PlusRo(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusRo - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_PlusRo');
    end;

    local procedure Row_OpenView_PlusRo()
    var
        P: TestPage "PAG OMb PlusRo";
    begin
        Init();
        if not TryOpenView_PlusRo(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusRo - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenView_PlusRo');
    end;

    local procedure Row_OpenNew_PlusMod()
    var
        P: TestPage "PAG OMb PlusMod";
    begin
        Init();
        if not TryOpenNew_PlusMod(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb PlusMod;pe=Yes;no=;nameE=No;noteE=Yes;rows=2;', Saw, 'OpenNew_PlusMod');
    end;

    local procedure Row_OpenEdit_PlusMod()
    var
        P: TestPage "PAG OMb PlusMod";
    begin
        Init();
        if not TryOpenEdit_PlusMod(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusMod - R1;pe=Yes;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenEdit_PlusMod');
    end;

    local procedure Row_OpenView_PlusMod()
    var
        P: TestPage "PAG OMb PlusMod";
    begin
        Init();
        if not TryOpenView_PlusMod(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusMod - R1;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_PlusMod');
    end;

    local procedure Row_OpenNew_PlusFld()
    var
        P: TestPage "PAG OMb PlusFld";
    begin
        Init();
        if not TryOpenNew_PlusFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb PlusFld;pe=Yes;no=;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_PlusFld');
    end;

    local procedure Row_OpenEdit_PlusFld()
    var
        P: TestPage "PAG OMb PlusFld";
    begin
        Init();
        if not TryOpenEdit_PlusFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusFld - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_PlusFld');
    end;

    local procedure Row_OpenView_PlusFld()
    var
        P: TestPage "PAG OMb PlusFld";
    begin
        Init();
        if not TryOpenView_PlusFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusFld - R1;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_PlusFld');
    end;

    local procedure Row_OpenNew_PlusExpr()
    var
        P: TestPage "PAG OMb PlusExpr";
    begin
        Init();
        if not TryOpenNew_PlusExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=New - PAG OMb PlusExpr;pe=Yes;no=;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_PlusExpr');
    end;

    local procedure Row_OpenEdit_PlusExpr()
    var
        P: TestPage "PAG OMb PlusExpr";
    begin
        Init();
        if not TryOpenEdit_PlusExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusExpr - First;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_PlusExpr');
    end;

    local procedure Row_OpenView_PlusExpr()
    var
        P: TestPage "PAG OMb PlusExpr";
    begin
        Init();
        if not TryOpenView_PlusExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb PlusExpr - First;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'OpenView_PlusExpr');
    end;

    local procedure Row_OpenNew_NavFld()
    var
        P: TestPage "PAG OMb NavFld";
    begin
        Init();
        if not TryOpenNew_NavFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb NavFld;pe=Yes;no=R1;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_NavFld');
    end;

    local procedure Row_OpenEdit_NavFld()
    var
        P: TestPage "PAG OMb NavFld";
    begin
        Init();
        if not TryOpenEdit_NavFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb NavFld;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_NavFld');
    end;

    local procedure Row_OpenView_NavFld()
    var
        P: TestPage "PAG OMb NavFld";
    begin
        Init();
        if not TryOpenView_NavFld(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb NavFld;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_NavFld');
    end;

    local procedure Row_OpenNew_NavExpr()
    var
        P: TestPage "PAG OMb NavExpr";
    begin
        Init();
        if not TryOpenNew_NavExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb NavExpr;pe=Yes;no=R1;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_NavExpr');
    end;

    local procedure Row_OpenEdit_NavExpr()
    var
        P: TestPage "PAG OMb NavExpr";
    begin
        Init();
        if not TryOpenEdit_NavExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb NavExpr;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_NavExpr');
    end;

    local procedure Row_OpenView_NavExpr()
    var
        P: TestPage "PAG OMb NavExpr";
    begin
        Init();
        if not TryOpenView_NavExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb NavExpr;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_NavExpr');
    end;

    local procedure Row_OpenNew_NavGiven()
    var
        P: TestPage "PAG OMb NavGiven";
    begin
        Init();
        if not TryOpenNew_NavGiven(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=Given;pe=Yes;no=R1;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_NavGiven');
    end;

    local procedure Row_OpenEdit_NavGiven()
    var
        P: TestPage "PAG OMb NavGiven";
    begin
        Init();
        if not TryOpenEdit_NavGiven(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=Given;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_NavGiven');
    end;

    local procedure Row_OpenView_NavGiven()
    var
        P: TestPage "PAG OMb NavGiven";
    begin
        Init();
        if not TryOpenView_NavGiven(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=Given;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_NavGiven');
    end;

    local procedure Row_OpenNew_DlgExpr()
    var
        P: TestPage "PAG OMb DlgExpr";
    begin
        Init();
        if not TryOpenNew_DlgExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());  S('rows', Row.Count()); end;
        Assert.AreEqual('cap=PAG OMb DlgExpr - First;pe=Yes;no=R1;nameE=Yes;noteE=Yes;rows=2;', Saw, 'OpenNew_DlgExpr');
    end;

    local procedure Row_OpenEdit_DlgExpr()
    var
        P: TestPage "PAG OMb DlgExpr";
    begin
        Init();
        if not TryOpenEdit_DlgExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb DlgExpr - First;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_DlgExpr');
    end;

    local procedure Row_OpenView_DlgExpr()
    var
        P: TestPage "PAG OMb DlgExpr";
    begin
        Init();
        if not TryOpenView_DlgExpr(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb DlgExpr - First;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenView_DlgExpr');
    end;

    local procedure Row_OpenEdit_RoCard()
    var
        P: TestPage "PAG OMb RoCard";
    begin
        Init();
        if not TryOpenEdit_RoCard(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoCard - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoCard');
    end;

    local procedure Row_Run_RoCard()
    var
        Pg: Page "PAG OMb RoCard";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb RoCard - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoCard');
    end;

    local procedure Row_OpenEdit_RoList()
    var
        P: TestPage "PAG OMb RoList";
    begin
        Init();
        if not TryOpenEdit_RoList(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoList;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoList');
    end;

    local procedure Row_Run_RoList()
    var
        Pg: Page "PAG OMb RoList";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb RoList;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoList');
    end;

    local procedure Row_OpenEdit_RoDoc()
    var
        P: TestPage "PAG OMb RoDoc";
    begin
        Init();
        if not TryOpenEdit_RoDoc(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoDoc - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoDoc');
    end;

    local procedure Row_Run_RoDoc()
    var
        Pg: Page "PAG OMb RoDoc";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb RoDoc - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoDoc');
    end;

    local procedure Row_OpenEdit_RoPlus()
    var
        P: TestPage "PAG OMb RoPlus";
    begin
        Init();
        if not TryOpenEdit_RoPlus(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoPlus - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoPlus');
    end;

    local procedure Row_Run_RoPlus()
    var
        Pg: Page "PAG OMb RoPlus";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb RoPlus - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoPlus');
    end;

    local procedure Row_OpenEdit_RoWksh()
    var
        P: TestPage "PAG OMb RoWksh";
    begin
        Init();
        if not TryOpenEdit_RoWksh(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoWksh;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoWksh');
    end;

    local procedure Row_Run_RoWksh()
    var
        Pg: Page "PAG OMb RoWksh";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('cap=PAG OMb RoWksh;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoWksh');
    end;

    local procedure Row_OpenEdit_RoDlg()
    var
        P: TestPage "PAG OMb RoDlg";
    begin
        Init();
        if not TryOpenEdit_RoDlg(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoDlg - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoDlg');
    end;

    local procedure Row_Run_RoDlg()
    var
        Pg: Page "PAG OMb RoDlg";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('cap=PAG OMb RoDlg - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoDlg');
    end;

    local procedure Row_OpenEdit_RoNav()
    var
        P: TestPage "PAG OMb RoNav";
    begin
        Init();
        if not TryOpenEdit_RoNav(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb RoNav;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_RoNav');
    end;

    local procedure Row_Run_RoNav()
    var
        Pg: Page "PAG OMb RoNav";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('cap=PAG OMb RoNav;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Run_RoNav');
    end;

    local procedure Row_OpenNew_Off()
    var
        P: TestPage "PAG OMb Off";
    begin
        Init();
        if not TryOpenNew_Off(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=New - PAG OMb Off;pe=Yes;no=;nameE=No;noteE=No;', Saw, 'OpenNew_Off');
    end;

    local procedure Row_OpenEdit_Off()
    var
        P: TestPage "PAG OMb Off";
    begin
        Init();
        if not TryOpenEdit_Off(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb Off - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_Off');
    end;

    local procedure Row_OpenNew_OffIns()
    var
        P: TestPage "PAG OMb OffIns";
    begin
        Init();
        if not TryOpenNew_OffIns(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('err=Sorry, the current permissions prevented the action. (Page 75102 PAG OMb OffIns Insert: AL Language Coverage Tests);', Saw, 'OpenNew_OffIns');
    end;

    local procedure Row_OpenEdit_OffIns()
    var
        P: TestPage "PAG OMb OffIns";
    begin
        Init();
        if not TryOpenEdit_OffIns(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb OffIns - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'OpenEdit_OffIns');
    end;

    local procedure Row_OpenNew_OffInit()
    var
        P: TestPage "PAG OMb OffInit";
    begin
        Init();
        if not TryOpenNew_OffInit(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=New - PAG OMb OffInit;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'OpenNew_OffInit');
    end;

    local procedure Row_OpenEdit_OffInit()
    var
        P: TestPage "PAG OMb OffInit";
    begin
        Init();
        if not TryOpenEdit_OffInit(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb OffInit - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_OffInit');
    end;

    local procedure Row_OpenNew_OffInitIns()
    var
        P: TestPage "PAG OMb OffInitIns";
    begin
        Init();
        if not TryOpenNew_OffInitIns(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('err=Sorry, the current permissions prevented the action. (Page 75104 PAG OMb OffInitIns Insert: AL Language Coverage Tests);', Saw, 'OpenNew_OffInitIns');
    end;

    local procedure Row_OpenEdit_OffInitIns()
    var
        P: TestPage "PAG OMb OffInitIns";
    begin
        Init();
        if not TryOpenEdit_OffInitIns(P) then S('err', GetLastErrorText()) else begin S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());   end;
        Assert.AreEqual('cap=PAG OMb OffInitIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'OpenEdit_OffInitIns');
    end;

    local procedure Row_Cr_List()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb List";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AList.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb List;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_List');
    end;

    local procedure Row_Cr_Doc()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb Doc";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ADoc.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb Doc;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_Doc');
    end;

    local procedure Row_Cr_Plus()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb Plus";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.APlus.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb Plus;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_Plus');
    end;

    local procedure Row_Cr_Dlg()
    var
        L: TestPage "PAG OMb Launch";
    begin
        Init();
        L.OpenEdit(); L.ADlg.Invoke();
        Assert.AreEqual('cap=PAG OMb Dlg;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_Dlg');
    end;

    local procedure Row_Cr_Nav()
    var
        L: TestPage "PAG OMb Launch";
    begin
        Init();
        L.OpenEdit(); L.ANav.Invoke();
        Assert.AreEqual('cap=PAG OMb Nav;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_Nav');
    end;

    local procedure Row_Cr_Off()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb Off";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOff.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb Off;pe=Yes;no=;nameE=No;noteE=No;', Saw, 'Cr_Off');
    end;

    local procedure Row_Cr_OffIns()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffIns.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffIns - R1;pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Cr_OffIns');
    end;

    local procedure Row_Cr_OffInit()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffInit";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffInit.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffInit;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Cr_OffInit');
    end;

    local procedure Row_Cr_OffInitEd()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffInit";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffInitEd.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=PAG OMb OffInit - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Cr_OffInitEd');
    end;

    local procedure Row_Cr_OffInitIns()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffInitIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffInitIns.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffInitIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Cr_OffInitIns');
    end;

    local procedure Row_Cr_OffInitInsEd()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffInitIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffInitInsEd.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=PAG OMb OffInitIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Cr_OffInitInsEd');
    end;

    local procedure Row_Cr_OffList()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffList";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffList.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffList;pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Cr_OffList');
    end;

    local procedure Row_Cr_OffDoc()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffDoc";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffDoc.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffDoc - R1;pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Cr_OffDoc');
    end;

    local procedure Row_Cr_OffPlus()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OffPlus";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOffPlus.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OffPlus - R1;pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Cr_OffPlus');
    end;

    local procedure Row_Cr_OffDlg()
    var
        L: TestPage "PAG OMb Launch";
    begin
        Init();
        L.OpenEdit(); L.AOffDlg.Invoke();
        Assert.AreEqual('cap=PAG OMb OffDlg - R1;pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Cr_OffDlg');
    end;

    local procedure Row_Cr_OnOn()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb OnOn";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AOnOn.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('cap=New - PAG OMb OnOn - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Cr_OnOn');
    end;

    local procedure Row_Cr_VOrder()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVOrder.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;next=Yes;no2=R2;first=Yes;no3=R1;', Saw, 'Cr_VOrder');
    end;

    local procedure Row_Cr_VWhere()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVWhere.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VIns - R2;pe=Yes;no=R2;nameE=Yes;noteE=Yes;next=No;no2=R2;first=Yes;no3=R2;', Saw, 'Cr_VWhere');
    end;

    local procedure Row_Cr_VBoth()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVBoth.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;next=Yes;no2=R2;first=Yes;no3=R1;', Saw, 'Cr_VBoth');
    end;

    local procedure Row_Cr_VLink()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVLink.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VIns - R2;pe=Yes;no=R2;nameE=Yes;noteE=Yes;next=No;no2=R2;first=Yes;no3=R2;', Saw, 'Cr_VLink');
    end;

    local procedure Row_Cr_VEdit()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VIns";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVEdit.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=PAG OMb VIns - R1;pe=Yes;no=R1;nameE=Yes;noteE=Yes;next=Yes;no2=R2;first=Yes;no3=R1;', Saw, 'Cr_VEdit');
    end;

    local procedure Row_Cr_VPlainOrder()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VPlain";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVPlainOrder.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VPlain;pe=Yes;no=;nameE=Yes;noteE=Yes;next=Yes;no2=R1;first=Yes;no3=R1;', Saw, 'Cr_VPlainOrder');
    end;

    local procedure Row_Cr_VPlainWhere()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VPlain";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVPlainWhere.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VPlain;pe=Yes;no=;nameE=Yes;noteE=Yes;next=Yes;no2=R2;first=Yes;no3=R2;', Saw, 'Cr_VPlainWhere');
    end;

    local procedure Row_Cr_VSrcCr()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VSrc";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVSrcCr.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VSrc - R2;pe=Yes;no=R2;nameE=Yes;noteE=Yes;next=Yes;no2=R1;first=Yes;no3=R2;', Saw, 'Cr_VSrcCr');
    end;

    local procedure Row_Cr_VListOrder()
    var
        L: TestPage "PAG OMb Launch";
        P: TestPage "PAG OMb VList";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.AVListOrder.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); S('next', P.Next()); S('no2', P."No.".Value()); S('first', P.First()); S('no3', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMb VList;pe=Yes;no=R1;nameE=Yes;noteE=Yes;next=Yes;no2=R2;first=Yes;no3=R1;', Saw, 'Cr_VListOrder');
    end;

    local procedure Row_Keep_Run2()
    var
        Pg: Page "PAG OMb Keep";
    begin
        Init();
        Pg.SetNote('before'); Pg.Run(); S('between', Pg.GetState()); Pg.Run(); S('after', Pg.GetState());
        Assert.AreEqual('opens=1;note=before;no=R1;between=0/;opens=1;note=;no=R1;after=0/;', Saw, 'Keep_Run2');
    end;

    local procedure Row_Keep_Modal2()
    var
        Pg: Page "PAG OMb Keep";
    begin
        Init();
        Pg.SetNote('before'); Pg.RunModal(); S('between', Pg.GetState()); Pg.RunModal(); S('after', Pg.GetState());
        Assert.AreEqual('opens=1;note=before;no=R1;between=1/typed;opens=2;note=typed;no=R1;after=2/typed;', Saw, 'Keep_Modal2');
    end;

    local procedure Row_Keep_Trap2()
    var
        Pg: Page "PAG OMb Keep";
        P: TestPage "PAG OMb Keep";
    begin
        Init();
        Pg.SetNote('before'); P.Trap(); Pg.Run(); S('opens', P.OpensF.Value()); S('note', P.NoteF.Value()); S('no', P."No.".Value()); P.NoteF.SetValue('typed'); P.Close(); S('between', Pg.GetState()); P.Trap(); Pg.Run(); S('opens', P.OpensF.Value()); S('note', P.NoteF.Value()); S('no', P."No.".Value()); P.NoteF.SetValue('typed'); P.Close(); S('after', Pg.GetState());
        Assert.AreEqual('opens=1;note=before;no=R1;between=0/;opens=1;note=;no=R1;after=0/;', Saw, 'Keep_Trap2');
    end;

    local procedure Row_Keep_Rec2()
    var
        Pg: Page "PAG OMb Keep";
    begin
        Init();
        Pg.Run(); Row.Get('R2'); Pg.SetRecord(Row); Pg.Run(); Pg.GetRecord(Row); S('rec', Row."No.");
        Assert.AreEqual('opens=1;note=;no=R1;opens=1;note=;no=R2;rec=;', Saw, 'Keep_Rec2');
    end;

    local procedure Init()
    begin
        Saw := '';
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'First';
        Row.Insert();
        Row."No." := 'R2';
        Row.Name := 'Second';
        Row.Insert();
        Commit();
    end;

    local procedure S(What: Text; Value: Variant)
    begin
        Saw += What + '=' + Format(Value) + ';';
    end;

    [TryFunction]

    local procedure TryOpenNew_Card(var P: TestPage "PAG OMb Card")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Card(var P: TestPage "PAG OMb Card")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Card(var P: TestPage "PAG OMb Card")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_List(var P: TestPage "PAG OMb List")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_List(var P: TestPage "PAG OMb List")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_List(var P: TestPage "PAG OMb List")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_Doc(var P: TestPage "PAG OMb Doc")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Doc(var P: TestPage "PAG OMb Doc")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Doc(var P: TestPage "PAG OMb Doc")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_Plus(var P: TestPage "PAG OMb Plus")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Plus(var P: TestPage "PAG OMb Plus")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Plus(var P: TestPage "PAG OMb Plus")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_Wksh(var P: TestPage "PAG OMb Wksh")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Wksh(var P: TestPage "PAG OMb Wksh")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Wksh(var P: TestPage "PAG OMb Wksh")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_Dlg(var P: TestPage "PAG OMb Dlg")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Dlg(var P: TestPage "PAG OMb Dlg")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Dlg(var P: TestPage "PAG OMb Dlg")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_Nav(var P: TestPage "PAG OMb Nav")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Nav(var P: TestPage "PAG OMb Nav")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_Nav(var P: TestPage "PAG OMb Nav")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_PlusRo(var P: TestPage "PAG OMb PlusRo")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_PlusRo(var P: TestPage "PAG OMb PlusRo")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_PlusRo(var P: TestPage "PAG OMb PlusRo")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_PlusMod(var P: TestPage "PAG OMb PlusMod")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_PlusMod(var P: TestPage "PAG OMb PlusMod")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_PlusMod(var P: TestPage "PAG OMb PlusMod")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_PlusFld(var P: TestPage "PAG OMb PlusFld")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_PlusFld(var P: TestPage "PAG OMb PlusFld")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_PlusFld(var P: TestPage "PAG OMb PlusFld")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_PlusExpr(var P: TestPage "PAG OMb PlusExpr")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_PlusExpr(var P: TestPage "PAG OMb PlusExpr")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_PlusExpr(var P: TestPage "PAG OMb PlusExpr")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_NavFld(var P: TestPage "PAG OMb NavFld")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_NavFld(var P: TestPage "PAG OMb NavFld")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_NavFld(var P: TestPage "PAG OMb NavFld")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_NavExpr(var P: TestPage "PAG OMb NavExpr")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_NavExpr(var P: TestPage "PAG OMb NavExpr")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_NavExpr(var P: TestPage "PAG OMb NavExpr")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_NavGiven(var P: TestPage "PAG OMb NavGiven")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_NavGiven(var P: TestPage "PAG OMb NavGiven")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_NavGiven(var P: TestPage "PAG OMb NavGiven")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenNew_DlgExpr(var P: TestPage "PAG OMb DlgExpr")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_DlgExpr(var P: TestPage "PAG OMb DlgExpr")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenView_DlgExpr(var P: TestPage "PAG OMb DlgExpr")
    begin
        P.OpenView();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoCard(var P: TestPage "PAG OMb RoCard")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoList(var P: TestPage "PAG OMb RoList")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoDoc(var P: TestPage "PAG OMb RoDoc")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoPlus(var P: TestPage "PAG OMb RoPlus")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoWksh(var P: TestPage "PAG OMb RoWksh")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoDlg(var P: TestPage "PAG OMb RoDlg")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenEdit_RoNav(var P: TestPage "PAG OMb RoNav")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenNew_Off(var P: TestPage "PAG OMb Off")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_Off(var P: TestPage "PAG OMb Off")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenNew_OffIns(var P: TestPage "PAG OMb OffIns")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_OffIns(var P: TestPage "PAG OMb OffIns")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenNew_OffInit(var P: TestPage "PAG OMb OffInit")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_OffInit(var P: TestPage "PAG OMb OffInit")
    begin
        P.OpenEdit();
    end;

    [TryFunction]

    local procedure TryOpenNew_OffInitIns(var P: TestPage "PAG OMb OffInitIns")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryOpenEdit_OffInitIns(var P: TestPage "PAG OMb OffInitIns")
    begin
        P.OpenEdit();
    end;

    [PageHandler]
    procedure H_Card(var P: TestPage "PAG OMb Card")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_List(var P: TestPage "PAG OMb List")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Doc(var P: TestPage "PAG OMb Doc")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Plus(var P: TestPage "PAG OMb Plus")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Wksh(var P: TestPage "PAG OMb Wksh")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_Dlg(var P: TestPage "PAG OMb Dlg")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_Nav(var P: TestPage "PAG OMb Nav")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_RoCard(var P: TestPage "PAG OMb RoCard")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_RoList(var P: TestPage "PAG OMb RoList")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_RoDoc(var P: TestPage "PAG OMb RoDoc")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_RoPlus(var P: TestPage "PAG OMb RoPlus")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_RoWksh(var P: TestPage "PAG OMb RoWksh")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_RoDlg(var P: TestPage "PAG OMb RoDlg")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_RoNav(var P: TestPage "PAG OMb RoNav")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HC_Dlg(var P: TestPage "PAG OMb Dlg")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HC_Nav(var P: TestPage "PAG OMb Nav")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HC_OffDlg(var P: TestPage "PAG OMb OffDlg")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Keep(var P: TestPage "PAG OMb Keep")
    begin
        S('opens', P.OpensF.Value()); S('note', P.NoteF.Value()); S('no', P."No.".Value()); P.NoteF.SetValue('typed');
    end;

    [ModalPageHandler]
    procedure HM_Keep(var P: TestPage "PAG OMb Keep")
    begin
        S('opens', P.OpensF.Value()); S('note', P.NoteF.Value()); S('no', P."No.".Value()); P.NoteF.SetValue('typed');
    end;
}
