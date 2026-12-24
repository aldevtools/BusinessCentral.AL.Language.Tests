// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: none (table "TVM Row" of TestFieldSetValueViewMode.al; own pages, pageextension and codeunits 85123 - 85145)
//   (writer TVS)
// local object: the pages' own triggers, properties and parts are under test
// Probe: al-runner issue 11491: whether SetValue on the key of a row the page holds is still ignored when the page is left in
//   another state (filter or key order set by the page, Rec changed without a store, subscribers, page properties, extension,
//   CurrPage.Editable, other page types, pending edits, parts, routes).
// Observe round: the expected strings are placeholders.

page 85123 "TVS Plain Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85124 "TVS Filtering Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.SetRange("No.", 'H');
    end;
}

page 85125 "TVS Descending Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Ascending(false);
        if Rec.FindFirst() then;
    end;
}

page 85126 "TVS Changing Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetRecord()
    var
        Log: Codeunit "TVS Log";
    begin
        Rec.Name := 'unsaved';
        Log.Add('g');
    end;
}

page 85127 "TVS Subscribed Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85128 "TVS No Modify Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;
    ModifyAllowed = false;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85129 "TVS Read Only Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;
    Editable = false;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85130 "TVS Extended Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85131 "TVS Locking Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
    actions
    {
        area(Processing)
        {
            action(Lock)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    CurrPage.Editable(false);
                end;
            }
        }
    }
}

page 85132 "TVS Twice Editable Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnInit()
    begin
        CurrPage.Editable(false);
    end;

    trigger OnOpenPage()
    begin
        CurrPage.Editable(true);
        CurrPage.Editable(true);
    end;
}

page 85133 "TVS Row Editable Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        CurrPage.Editable(false);
    end;
}

page 85134 "TVS Document"
{
    PageType = Document;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 85135 "TVS Worksheet"
{
    PageType = Worksheet;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 85136 "TVS New Trigger Card"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Log: Codeunit "TVS Log";
    begin
        Log.Add('n');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        Log: Codeunit "TVS Log";
    begin
        Log.Add('i');
        exit(true);
    end;

    trigger OnClosePage()
    var
        Log: Codeunit "TVS Log";
    begin
        Log.Add('z');
    end;
}

page 85137 "TVS Stored Part"
{
    PageType = ListPart;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
    }
}

page 85138 "TVS Temp Card Part"
{
    PageType = CardPart;
    SourceTable = "TVM Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec."No." := 'H';
        Rec.Name := 'name';
        Rec.Insert();
    end;
}

page 85139 "TVS Stored Part Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVS Stored Part") { ApplicationArea = All; }
        }
    }
}

page 85140 "TVS Linked Part Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVS Stored Part") { ApplicationArea = All; SubPageLink = "No." = field("No."); }
        }
    }
}

page 85141 "TVS Card Part Host"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec."No.") { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
            part(Lines; "TVS Temp Card Part") { ApplicationArea = All; }
        }
    }
}

pageextension 85142 "TVS Extended Card Ext" extends "TVS Extended Card"
{
    ModifyAllowed = false;
}

codeunit 85145 "TVS Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Clear()
    begin
        Entries := '';
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry;
    end;

    procedure Dump(): Text
    begin
        exit(Entries);
    end;

    procedure Fill(var Row: Record "TVM Row")
    begin
        Row.Init();
        Row."No." := 'H';
        Row.Name := 'name';
        Row.Insert();
    end;

    procedure FillThree(var Row: Record "TVM Row")
    var
        No: Integer;
    begin
        for No := 1 to 3 do begin
            Row.Init();
            Row."No." := 'R' + Format(No);
            Row.Insert();
        end;
        Row.FindFirst();
    end;
}

codeunit 85143 "TVS Subscriber"
{
    [EventSubscriber(ObjectType::Page, Page::"TVS Subscribed Card", 'OnOpenPageEvent', '', false, false)]
    local procedure OnOpen(var Rec: Record "TVM Row")
    var
        Log: Codeunit "TVS Log";
    begin
        Log.Add('o');
    end;

    [EventSubscriber(ObjectType::Page, Page::"TVS Subscribed Card", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnRead(var Rec: Record "TVM Row")
    var
        Log: Codeunit "TVS Log";
    begin
        Log.Add('g');
    end;
}

codeunit 85144 "TVS Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TVS Log";
        Modal: Text;
        ModalValue: Text;

    [Test]
    procedure TestField_SetValue_FilteringOnOpen_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after OnOpenPage set a filter.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Filtering Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet1(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose1(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_FilteringOnOpen_OpenView_Key_TooLong()
    // CLAIM: Overlong SetValue on the key after OnOpenPage set a filter.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Filtering Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet1(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose1(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_DescendingOnOpen_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after OnOpenPage turned the key descending.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Descending Card";
        Seen: Text;
    begin
        Initialize();
        Log.FillThree(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet2(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose2(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ChangingOnRead_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after OnAfterGetRecord changed Rec without storing it.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Changing Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet3(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose3(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ChangingOnRead_OpenView_Key_TooLong()
    // CLAIM: Overlong SetValue on the key after OnAfterGetRecord changed Rec.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Changing Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet3(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose3(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Subscribed_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a page with page event subscribers.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Subscribed Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet4(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose4(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ModifyNotAllowed_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a page with ModifyAllowed = false.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS No Modify Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet5(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose5(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ModifyNotAllowed_OpenEdit_Key_TooLong()
    // CLAIM: Overlong SetValue on the key of a page with ModifyAllowed = false.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS No Modify Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet5(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose5(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_PageNotEditable_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a stored page with Editable = false.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Read Only Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet6(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose6(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ExtensionModifyNotAllowed_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a page whose extension sets ModifyAllowed = false.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Extended Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet7(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose7(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_LockedByAction_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after an action called CurrPage.Editable(false).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Locking Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.Lock.Invoke();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet8(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose8(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_EditableTwice_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after repeated CurrPage.Editable calls.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Twice Editable Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet9(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose9(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_EditableOnCurrRecord_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after OnAfterGetCurrRecord called CurrPage.Editable(false).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Row Editable Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet10(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose10(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Document_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a Document page.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Document";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet11(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose11(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Worksheet_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a Worksheet page.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Worksheet";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet12(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose12(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_BlankKeyRow_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a loaded row whose key is blank.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Row.Init();
        Row.Name := 'setup';
        Row.Insert();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Twice_OpenEdit_Key_Other()
    // CLAIM: A second SetValue on the key.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.IdCtl.SetValue('J');
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ViewThenEdit_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after the View and Edit actions of the page.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.View().Invoke();
        P.Edit().Invoke();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_EditFromOpenView_Key_Other()
    // CLAIM: SetValue on the key after OpenView and the Edit action.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        P.Edit().Invoke();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_AfterFieldWrite_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key while an edit of another field is pending.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.NameCtl.SetValue('typed');
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_AfterFieldWrite_OpenEdit_Key_TooLong()
    // CLAIM: Overlong SetValue on the key while an edit of another field is pending.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.NameCtl.SetValue('typed');
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_ThenFieldWrite_OpenEdit_Name_Other()
    // CLAIM: A field write after an ignored key write.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.IdCtl.SetValue('K');
        Log.Clear();
        Seen := 'at=' + P.IdCtl.Value();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet14(P, 'typed'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_AfterSavedNewRow_Key_Other()
    // CLAIM: SetValue on the key of a row the page inserted and then moved back to.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        P.IdCtl.SetValue('N');
        P.New();
        P.Previous();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_NewThenFirst_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key after New(), a saved row and First().
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.New();
        P.IdCtl.SetValue('N');
        P.First();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_NewTriggers_OpenEdit_Key_Other()
    // CLAIM: SetValue on the key of a loaded row of a page with new-row triggers.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS New Trigger Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value() + ';openlog=' + Log.Dump();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet15(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose14(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_Trap_Key_Other()
    // CLAIM: SetValue on the key of a trapped page run.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.Trap();
        Page.Run(Page::"TVS Plain Card", Row);
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet13(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose13(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    [HandlerFunctions('PlainModalHandler')]
    procedure TestField_SetValue_Modal_Key_Other()
    // CLAIM: SetValue on the key of a modal page.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        Modal := '';
        ModalValue := 'K';
        Page.RunModal(Page::"TVS Plain Card", Row);
        Seen := Modal + ';closed=' + Rows();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    [HandlerFunctions('PlainModalHandler')]
    procedure TestField_SetValue_Modal_Key_TooLong()
    // CLAIM: Overlong SetValue on the key of a modal page.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Plain Card";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        Modal := '';
        ModalValue := 'ABCDEFGHIJK';
        Page.RunModal(Page::"TVS Plain Card", Row);
        Seen := Modal + ';closed=' + Rows();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_StoredPart_OpenEdit_PartKey_Other()
    // CLAIM: SetValue on the key of a part row (StoredPart).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet16(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose15(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_StoredPart_OpenView_PartKey_TooLong()
    // CLAIM: Overlong SetValue on the key of a part row (StoredPart).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet16(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose15(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_LinkedPart_OpenEdit_PartKey_Other()
    // CLAIM: SetValue on the key of a part row (LinkedPart).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Linked Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet17(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose16(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_LinkedPart_OpenView_PartKey_TooLong()
    // CLAIM: Overlong SetValue on the key of a part row (LinkedPart).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Linked Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet17(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose16(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPartPage_OpenEdit_PartKey_Other()
    // CLAIM: SetValue on the key of a part row (TempCardPartPage).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Card Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet18(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose17(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_TempCardPartPage_OpenView_PartKey_TooLong()
    // CLAIM: Overlong SetValue on the key of a part row (TempCardPartPage).
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Card Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenView();
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet18(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        ClearLastError();
        Seen += ';close=' + Format(TryClose17(P)) + '/' + GetLastErrorText();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_StoredPart_AfterHostWrite_PartKey_Other()
    // CLAIM: SetValue on a part key while the host has a pending edit.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.NameCtl.SetValue('typed');
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        P.Lines.IdCtl.SetValue('K');
        Seen += ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [Test]
    procedure TestField_SetValue_StoredPart_AfterPartWrite_PartKey_Other()
    // CLAIM: SetValue on a part key while the part has a pending edit.
    var
        Row: Record "TVM Row";
        P: TestPage "TVS Stored Part Host";
        Seen: Text;
    begin
        Initialize();
        Log.Fill(Row);
        P.OpenEdit();
        P.Lines.NameCtl.SetValue('typed');
        Seen := 'ed=' + Format(P.Editable()) + ';at=' + P.Lines.IdCtl.Value();
        Log.Clear();
        ClearLastError();
        Seen += ';ok=' + Format(TrySet16(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        Log.Clear();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> 'observe' then
            Error('%1', Seen);
    end;

    [ModalPageHandler]
    procedure PlainModalHandler(var P: TestPage "TVS Plain Card")
    begin
        Modal := 'ed=' + Format(P.Editable()) + ';at=' + P.IdCtl.Value();
        ClearLastError();
        Modal += ';ok=' + Format(TrySetModal(P));
        Modal += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';rows=' + Rows();
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TrySetModal(var P: TestPage "TVS Plain Card")
    begin
        P.IdCtl.SetValue(ModalValue);
    end;

    [TryFunction]
    local procedure TrySet1(var P: TestPage "TVS Filtering Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet2(var P: TestPage "TVS Descending Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet3(var P: TestPage "TVS Changing Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet4(var P: TestPage "TVS Subscribed Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet5(var P: TestPage "TVS No Modify Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet6(var P: TestPage "TVS Read Only Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet7(var P: TestPage "TVS Extended Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet8(var P: TestPage "TVS Locking Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet9(var P: TestPage "TVS Twice Editable Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet10(var P: TestPage "TVS Row Editable Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet11(var P: TestPage "TVS Document"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet12(var P: TestPage "TVS Worksheet"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet13(var P: TestPage "TVS Plain Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet14(var P: TestPage "TVS Plain Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet15(var P: TestPage "TVS New Trigger Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet16(var P: TestPage "TVS Stored Part Host"; Value: Text)
    begin
        P.Lines.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet17(var P: TestPage "TVS Linked Part Host"; Value: Text)
    begin
        P.Lines.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySet18(var P: TestPage "TVS Card Part Host"; Value: Text)
    begin
        P.Lines.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TryClose1(var P: TestPage "TVS Filtering Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose2(var P: TestPage "TVS Descending Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose3(var P: TestPage "TVS Changing Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose4(var P: TestPage "TVS Subscribed Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose5(var P: TestPage "TVS No Modify Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose6(var P: TestPage "TVS Read Only Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose7(var P: TestPage "TVS Extended Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose8(var P: TestPage "TVS Locking Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose9(var P: TestPage "TVS Twice Editable Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose10(var P: TestPage "TVS Row Editable Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose11(var P: TestPage "TVS Document")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose12(var P: TestPage "TVS Worksheet")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose13(var P: TestPage "TVS Plain Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose14(var P: TestPage "TVS New Trigger Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose15(var P: TestPage "TVS Stored Part Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose16(var P: TestPage "TVS Linked Part Host")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryClose17(var P: TestPage "TVS Card Part Host")
    begin
        P.Close();
    end;

    local procedure Initialize()
    var
        Row: Record "TVM Row";
    begin
        Row.DeleteAll();
        Log.Clear();
    end;

    local procedure Rows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + ',';
            until Row.Next() = 0;
        exit(Result);
    end;
}
