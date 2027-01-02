// Scope: in-scope (Cloud). TestPage in a ModalPageHandler.
// Which built-in OK and Cancel a modal page offers, and whether Enabled() is true, for the page types List, Card,
// Worksheet and no PageType: Page.RunModal with and without Rec, Page.RunModal(0, Rec), a Page variable with and without
// LookupMode(true), the return value used and not used, CurrPage.Editable and CurrPage.LookupMode in OnOpenPage, a
// temporary source, a page extension, a new record, and no, one, two and fifty rows.
// Cells: every test runs the routes of one page and observes OK and CA (Cancel) as Format(Enabled(), 0, 9) or the error
// code, RET as the Action returned, INV after an Invoke() that raised nothing.
// local object: the page types and triggers are what the test checks
// BC versions: 27, 28, 29

table 67003 "PGA BX L Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PGA BX L Plain";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67165 "PGA BX L Plain"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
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

page 67166 "PGA BX L NoEdit"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
    ApplicationArea = All;
    Editable = false;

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

page 67167 "PGA BX L CurrNoEdit"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 67168 "PGA BX L LMTrig"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 67169 "PGA BX L LMOff"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

page 67170 "PGA BX L Temp"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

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

    trigger OnOpenPage()
    begin
        Rec."Code" := 'T';
        Rec.Insert();
    end;
}

page 67171 "PGA BX L TempE"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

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

page 67172 "PGA BX L Ext"
{
    PageType = List;
    SourceTable = "PGA BX L Row";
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

pageextension 67000 "PGA BX L PageExt" extends "PGA BX L Ext"
{
    layout
    {
        addlast(Content)
        {
            field(ExtName; Rec.Name) { ApplicationArea = All; Caption = 'ExtName'; }
        }
    }
}

table 67004 "PGA BX C Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PGA BX C Plain";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67173 "PGA BX C Plain"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67174 "PGA BX C NoEdit"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67175 "PGA BX C CurrNoEdit"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 67176 "PGA BX C LMTrig"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 67177 "PGA BX C LMOff"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

page 67178 "PGA BX C Temp"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."Code" := 'T';
        Rec.Insert();
    end;
}

page 67179 "PGA BX C TempE"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67180 "PGA BX C Ext"
{
    PageType = Card;
    SourceTable = "PGA BX C Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

pageextension 67001 "PGA BX C PageExt" extends "PGA BX C Ext"
{
    layout
    {
        addlast(Content)
        {
            field(ExtName; Rec.Name) { ApplicationArea = All; Caption = 'ExtName'; }
        }
    }
}

table 67005 "PGA BX W Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PGA BX W Plain";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67181 "PGA BX W Plain"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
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

page 67182 "PGA BX W NoEdit"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
    ApplicationArea = All;
    Editable = false;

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

page 67183 "PGA BX W CurrNoEdit"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 67184 "PGA BX W LMTrig"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 67185 "PGA BX W LMOff"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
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

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

page 67186 "PGA BX W Temp"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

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

    trigger OnOpenPage()
    begin
        Rec."Code" := 'T';
        Rec.Insert();
    end;
}

page 67187 "PGA BX W TempE"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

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

page 67188 "PGA BX W Ext"
{
    PageType = Worksheet;
    SourceTable = "PGA BX W Row";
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

pageextension 67002 "PGA BX W PageExt" extends "PGA BX W Ext"
{
    layout
    {
        addlast(Content)
        {
            field(ExtName; Rec.Name) { ApplicationArea = All; Caption = 'ExtName'; }
        }
    }
}

table 67006 "PGA BX N Row"
{
    DataClassification = SystemMetadata;
    LookupPageId = "PGA BX N Plain";

    fields
    {
        field(1; "Code"; Code[10]) { DataClassification = SystemMetadata; }
        field(2; Name; Text[30]) { DataClassification = SystemMetadata; }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 67189 "PGA BX N Plain"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67190 "PGA BX N NoEdit"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;
    Editable = false;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67191 "PGA BX N CurrNoEdit"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable(false);
    end;
}

page 67192 "PGA BX N LMTrig"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(true);
    end;
}

page 67193 "PGA BX N LMOff"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.LookupMode(false);
    end;
}

page 67194 "PGA BX N Temp"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }

    trigger OnOpenPage()
    begin
        Rec."Code" := 'T';
        Rec.Insert();
    end;
}

page 67195 "PGA BX N TempE"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 67196 "PGA BX N Ext"
{
    SourceTable = "PGA BX N Row";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("Code"; Rec."Code") { ApplicationArea = All; }
                field(Name; Rec.Name) { ApplicationArea = All; }
        }
    }
}

pageextension 67003 "PGA BX N PageExt" extends "PGA BX N Ext"
{
    layout
    {
        addlast(Content)
        {
            field(ExtName; Rec.Name) { ApplicationArea = All; Caption = 'ExtName'; }
        }
    }
}

codeunit 67027 "PGA BX L Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cell: Text;

    local procedure Start(NewCell: Text; Rows: Integer; var Row: Record "PGA BX L Row")
    var
        I: Integer;
    begin
        Cell := NewCell;
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain()
    var
        Row: Record "PGA BX L Row";
        Pg6: Page "PGA BX L Plain";
        Pg7: Page "PGA BX L Plain";
        Pg8: Page "PGA BX L Plain";
        Pg9: Page "PGA BX L Plain";
        Pg13: Page "PGA BX L Plain";
        Pg14: Page "PGA BX L Plain";
        Pg15: Page "PGA BX L Plain";
        Pg18: Page "PGA BX L Plain";
        Pg20: Page "PGA BX L Plain";
        Pg21: Page "PGA BX L Plain";
    begin
        Start('L_Plain_SRec_Used', 2, Row);
        Observer.Observe('L_Plain_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX L Plain", Row)));
        Observer.Expect('L_Plain_SRec_Used|OK', 'true');
        Observer.Expect('L_Plain_SRec_Used|CA', 'true');
        Observer.Expect('L_Plain_SRec_Used|RET', 'LookupCancel');
        Start('L_Plain_SRec_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX L Plain", Row);
        Observer.Expect('L_Plain_SRec_Stmt|OK', 'true');
        Observer.Expect('L_Plain_SRec_Stmt|CA', 'ERR TestActionNotFound');
        Start('L_Plain_SNo_Used', 2, Row);
        Observer.Observe('L_Plain_SNo_Used|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Plain_SNo_Used|OK', 'true');
        Observer.Expect('L_Plain_SNo_Used|CA', 'true');
        Observer.Expect('L_Plain_SNo_Used|RET', 'LookupCancel');
        Start('L_Plain_SNo_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX L Plain");
        Observer.Expect('L_Plain_SNo_Stmt|OK', 'true');
        Observer.Expect('L_Plain_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('L_Plain_SId0_Used', 2, Row);
        Observer.Observe('L_Plain_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('L_Plain_SId0_Used|OK', 'true');
        Observer.Expect('L_Plain_SId0_Used|CA', 'true');
        Observer.Expect('L_Plain_SId0_Used|RET', 'LookupCancel');
        Start('L_Plain_SId0_Stmt', 2, Row);
        Page.RunModal(0, Row);
        Observer.Expect('L_Plain_SId0_Stmt|OK', 'true');
        Observer.Expect('L_Plain_SId0_Stmt|CA', 'ERR TestActionNotFound');
        Start('L_Plain_VNo_Used', 2, Row);
        Observer.Observe('L_Plain_VNo_Used|RET', Format(Pg6.RunModal()));
        Observer.Expect('L_Plain_VNo_Used|OK', 'true');
        Observer.Expect('L_Plain_VNo_Used|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Plain_VNo_Used|RET', 'OK');
        Start('L_Plain_VNo_Stmt', 2, Row);
        Pg7.RunModal();
        Observer.Expect('L_Plain_VNo_Stmt|OK', 'true');
        Observer.Expect('L_Plain_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('L_Plain_VLM_Used', 2, Row);
        Pg8.LookupMode(true);
        Observer.Observe('L_Plain_VLM_Used|RET', Format(Pg8.RunModal()));
        Observer.Expect('L_Plain_VLM_Used|OK', 'true');
        Observer.Expect('L_Plain_VLM_Used|CA', 'true');
        Observer.Expect('L_Plain_VLM_Used|RET', 'LookupCancel');
        Start('L_Plain_VLM_Stmt', 2, Row);
        Pg9.LookupMode(true);
        Pg9.RunModal();
        Observer.Expect('L_Plain_VLM_Stmt|OK', 'true');
        Observer.Expect('L_Plain_VLM_Stmt|CA', 'true');
        Start('L_Rows0_SNo', 0, Row);
        Observer.Observe('L_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_SNo|CA', 'true');
        Observer.Expect('L_Rows0_SNo|RET', 'LookupCancel');
        Start('L_Rows1_SNo', 1, Row);
        Observer.Observe('L_Rows1_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Rows1_SNo|OK', 'true');
        Observer.Expect('L_Rows1_SNo|CA', 'true');
        Observer.Expect('L_Rows1_SNo|RET', 'LookupCancel');
        Start('L_Rows50_SNo', 50, Row);
        Observer.Observe('L_Rows50_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Rows50_SNo|OK', 'true');
        Observer.Expect('L_Rows50_SNo|CA', 'true');
        Observer.Expect('L_Rows50_SNo|RET', 'LookupCancel');
        Start('L_Rows0_VNo', 0, Row);
        Observer.Observe('L_Rows0_VNo|RET', Format(Pg13.RunModal()));
        Observer.Expect('L_Rows0_VNo|OK', 'true');
        Observer.Expect('L_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_VNo|RET', 'OK');
        Start('L_Rows1_VNo', 1, Row);
        Observer.Observe('L_Rows1_VNo|RET', Format(Pg14.RunModal()));
        Observer.Expect('L_Rows1_VNo|OK', 'true');
        Observer.Expect('L_Rows1_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows1_VNo|RET', 'OK');
        Start('L_Rows50_VNo', 50, Row);
        Observer.Observe('L_Rows50_VNo|RET', Format(Pg15.RunModal()));
        Observer.Expect('L_Rows50_VNo|OK', 'true');
        Observer.Expect('L_Rows50_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows50_VNo|RET', 'OK');
        Start('L_Rows0_SRec_Used', 0, Row);
        Observer.Observe('L_Rows0_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX L Plain", Row)));
        Observer.Expect('L_Rows0_SRec_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_SRec_Used|CA', 'true');
        Observer.Expect('L_Rows0_SRec_Used|RET', 'LookupCancel');
        Start('L_Rows0_SId0_Used', 0, Row);
        Observer.Observe('L_Rows0_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('L_Rows0_SId0_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_SId0_Used|CA', 'true');
        Observer.Expect('L_Rows0_SId0_Used|RET', 'LookupCancel');
        Start('L_Rows0_VLM_Used', 0, Row);
        Pg18.LookupMode(true);
        Observer.Observe('L_Rows0_VLM_Used|RET', Format(Pg18.RunModal()));
        Observer.Expect('L_Rows0_VLM_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_VLM_Used|CA', 'true');
        Observer.Expect('L_Rows0_VLM_Used|RET', 'LookupCancel');
        Start('L_Rows0_SNo_Stmt', 0, Row);
        Page.RunModal(Page::"PGA BX L Plain");
        Observer.Expect('L_Rows0_SNo_Stmt|OK', 'true');
        Observer.Expect('L_Rows0_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('L_Rows0_VLM_Stmt', 0, Row);
        Pg20.LookupMode(true);
        Pg20.RunModal();
        Observer.Expect('L_Rows0_VLM_Stmt|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Rows0_VLM_Stmt|CA', 'true');
        Start('L_Rows0_VNo_Stmt', 0, Row);
        Pg21.RunModal();
        Observer.Expect('L_Rows0_VNo_Stmt|OK', 'true');
        Observer.Expect('L_Rows0_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_NoEdit')]
    procedure NoEdit()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L NoEdit";
    begin
        Start('L_NoEdit_SNo', 2, Row);
        Observer.Observe('L_NoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX L NoEdit")));
        Observer.Expect('L_NoEdit_SNo|OK', 'true');
        Observer.Expect('L_NoEdit_SNo|CA', 'true');
        Observer.Expect('L_NoEdit_SNo|RET', 'LookupCancel');
        Start('L_NoEdit_VNo', 2, Row);
        Observer.Observe('L_NoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_NoEdit_VNo|OK', 'true');
        Observer.Expect('L_NoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_NoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_CurrNoEdit')]
    procedure CurrNoEdit()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L CurrNoEdit";
    begin
        Start('L_CurrNoEdit_SNo', 2, Row);
        Observer.Observe('L_CurrNoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX L CurrNoEdit")));
        Observer.Expect('L_CurrNoEdit_SNo|OK', 'true');
        Observer.Expect('L_CurrNoEdit_SNo|CA', 'true');
        Observer.Expect('L_CurrNoEdit_SNo|RET', 'LookupCancel');
        Start('L_CurrNoEdit_VNo', 2, Row);
        Observer.Observe('L_CurrNoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_CurrNoEdit_VNo|OK', 'true');
        Observer.Expect('L_CurrNoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_CurrNoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig')]
    procedure LMTrig()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMTrig";
        Pg3: Page "PGA BX L LMTrig";
        Pg5: Page "PGA BX L LMTrig";
        Pg6: Page "PGA BX L LMTrig";
    begin
        Start('L_LMTrig_SNo', 2, Row);
        Observer.Observe('L_LMTrig_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMTrig")));
        Observer.Expect('L_LMTrig_SNo|OK', 'true');
        Observer.Expect('L_LMTrig_SNo|CA', 'true');
        Observer.Expect('L_LMTrig_SNo|RET', 'LookupCancel');
        Start('L_LMTrig_VNo', 2, Row);
        Observer.Observe('L_LMTrig_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMTrig_VNo|OK', 'true');
        Observer.Expect('L_LMTrig_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_LMTrig_VNo|RET', 'OK');
        Start('L_LMTrig_SStmt', 2, Row);
        Page.RunModal(Page::"PGA BX L LMTrig");
        Observer.Expect('L_LMTrig_SStmt|OK', 'true');
        Observer.Expect('L_LMTrig_SStmt|CA', 'ERR TestActionNotFound');
        Start('L_LMTrig_VLM', 2, Row);
        Pg3.LookupMode(true);
        Observer.Observe('L_LMTrig_VLM|RET', Format(Pg3.RunModal()));
        Observer.Expect('L_LMTrig_VLM|OK', 'true');
        Observer.Expect('L_LMTrig_VLM|CA', 'true');
        Observer.Expect('L_LMTrig_VLM|RET', 'LookupCancel');
        Start('L_LMTrig_Rows0_SNo', 0, Row);
        Observer.Observe('L_LMTrig_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMTrig")));
        Observer.Expect('L_LMTrig_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_LMTrig_Rows0_SNo|CA', 'true');
        Observer.Expect('L_LMTrig_Rows0_SNo|RET', 'LookupCancel');
        Start('L_LMTrig_Rows0_VNo', 0, Row);
        Observer.Observe('L_LMTrig_Rows0_VNo|RET', Format(Pg5.RunModal()));
        Observer.Expect('L_LMTrig_Rows0_VNo|OK', 'true');
        Observer.Expect('L_LMTrig_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_LMTrig_Rows0_VNo|RET', 'OK');
        Start('L_LMTrig_Rows0_VLM', 0, Row);
        Pg6.LookupMode(true);
        Observer.Observe('L_LMTrig_Rows0_VLM|RET', Format(Pg6.RunModal()));
        Observer.Expect('L_LMTrig_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_LMTrig_Rows0_VLM|CA', 'true');
        Observer.Expect('L_LMTrig_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Temp()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Temp";
    begin
        Start('L_Temp_SNo', 2, Row);
        Observer.Observe('L_Temp_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Temp")));
        Observer.Expect('L_Temp_SNo|OK', 'true');
        Observer.Expect('L_Temp_SNo|CA', 'true');
        Observer.Expect('L_Temp_SNo|RET', 'LookupCancel');
        Start('L_Temp_VNo', 2, Row);
        Observer.Observe('L_Temp_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_Temp_VNo|OK', 'true');
        Observer.Expect('L_Temp_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Temp_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Ext')]
    procedure Ext()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Ext";
    begin
        Start('L_Ext_SNo', 2, Row);
        Observer.Observe('L_Ext_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Ext")));
        Observer.Expect('L_Ext_SNo|OK', 'true');
        Observer.Expect('L_Ext_SNo|CA', 'true');
        Observer.Expect('L_Ext_SNo|RET', 'LookupCancel');
        Start('L_Ext_VNo', 2, Row);
        Observer.Observe('L_Ext_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_Ext_VNo|OK', 'true');
        Observer.Expect('L_Ext_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Ext_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_New')]
    procedure Plain_New()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Plain";
        Pg3: Page "PGA BX L Plain";
        Pg4: Page "PGA BX L Plain";
    begin
        Start('L_NewRec_SNo', 2, Row);
        Observer.Observe('L_NewRec_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_NewRec_SNo|OK', 'true');
        Observer.Expect('L_NewRec_SNo|CA', 'true');
        Observer.Expect('L_NewRec_SNo|RET', 'LookupCancel');
        Start('L_NewRec_VNo', 2, Row);
        Observer.Observe('L_NewRec_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_NewRec_VNo|OK', 'true');
        Observer.Expect('L_NewRec_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_NewRec_VNo|RET', 'OK');
        Start('L_NewRecEmpty_SNo', 0, Row);
        Observer.Observe('L_NewRecEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_NewRecEmpty_SNo|OK', 'true');
        Observer.Expect('L_NewRecEmpty_SNo|CA', 'true');
        Observer.Expect('L_NewRecEmpty_SNo|RET', 'LookupCancel');
        Start('L_NewRecEmpty_VNo', 0, Row);
        Observer.Observe('L_NewRecEmpty_VNo|RET', Format(Pg3.RunModal()));
        Observer.Expect('L_NewRecEmpty_VNo|OK', 'true');
        Observer.Expect('L_NewRecEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_NewRecEmpty_VNo|RET', 'OK');
        Start('L_NewRecEmpty_VLM', 0, Row);
        Pg4.LookupMode(true);
        Observer.Observe('L_NewRecEmpty_VLM|RET', Format(Pg4.RunModal()));
        Observer.Expect('L_NewRecEmpty_VLM|OK', 'true');
        Observer.Expect('L_NewRecEmpty_VLM|CA', 'true');
        Observer.Expect('L_NewRecEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff')]
    procedure LMOff()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMOff";
        Pg2: Page "PGA BX L LMOff";
        Pg4: Page "PGA BX L LMOff";
        Pg5: Page "PGA BX L LMOff";
    begin
        Start('L_LMOff_SNo', 2, Row);
        Observer.Observe('L_LMOff_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMOff")));
        Observer.Expect('L_LMOff_SNo|OK', 'true');
        Observer.Expect('L_LMOff_SNo|CA', 'true');
        Observer.Expect('L_LMOff_SNo|RET', 'LookupCancel');
        Start('L_LMOff_VNo', 2, Row);
        Observer.Observe('L_LMOff_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMOff_VNo|OK', 'true');
        Observer.Expect('L_LMOff_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_LMOff_VNo|RET', 'OK');
        Start('L_LMOff_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_LMOff_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_LMOff_VLM|OK', 'true');
        Observer.Expect('L_LMOff_VLM|CA', 'true');
        Observer.Expect('L_LMOff_VLM|RET', 'LookupCancel');
        Start('L_LMOff_Rows0_SNo', 0, Row);
        Observer.Observe('L_LMOff_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMOff")));
        Observer.Expect('L_LMOff_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_LMOff_Rows0_SNo|CA', 'true');
        Observer.Expect('L_LMOff_Rows0_SNo|RET', 'LookupCancel');
        Start('L_LMOff_Rows0_VNo', 0, Row);
        Observer.Observe('L_LMOff_Rows0_VNo|RET', Format(Pg4.RunModal()));
        Observer.Expect('L_LMOff_Rows0_VNo|OK', 'true');
        Observer.Expect('L_LMOff_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_LMOff_Rows0_VNo|RET', 'OK');
        Start('L_LMOff_Rows0_VLM', 0, Row);
        Pg5.LookupMode(true);
        Observer.Observe('L_LMOff_Rows0_VLM|RET', Format(Pg5.RunModal()));
        Observer.Expect('L_LMOff_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_LMOff_Rows0_VLM|CA', 'true');
        Observer.Expect('L_LMOff_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_Filtered')]
    procedure Plain_Filtered()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Plain";
        Pg2: Page "PGA BX L Plain";
    begin
        Start('L_Filtered_SNo', 2, Row);
        Observer.Observe('L_Filtered_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Filtered_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Filtered_SNo|CA', 'true');
        Observer.Expect('L_Filtered_SNo|RET', 'LookupCancel');
        Start('L_Filtered_VNo', 2, Row);
        Observer.Observe('L_Filtered_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_Filtered_VNo|OK', 'true');
        Observer.Expect('L_Filtered_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_Filtered_VNo|RET', 'OK');
        Start('L_Filtered_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_Filtered_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_Filtered_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_Filtered_VLM|CA', 'true');
        Observer.Expect('L_Filtered_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_TempE')]
    procedure TempE()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L TempE";
        Pg2: Page "PGA BX L TempE";
    begin
        Start('L_TempEmpty_SNo', 2, Row);
        Observer.Observe('L_TempEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX L TempE")));
        Observer.Expect('L_TempEmpty_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_TempEmpty_SNo|CA', 'true');
        Observer.Expect('L_TempEmpty_SNo|RET', 'LookupCancel');
        Start('L_TempEmpty_VNo', 2, Row);
        Observer.Observe('L_TempEmpty_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_TempEmpty_VNo|OK', 'true');
        Observer.Expect('L_TempEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('L_TempEmpty_VNo|RET', 'OK');
        Start('L_TempEmpty_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_TempEmpty_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_TempEmpty_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('L_TempEmpty_VLM|CA', 'true');
        Observer.Expect('L_TempEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeOK')]
    procedure LMTrig_InvokeOK()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMTrig";
        Pg2: Page "PGA BX L LMTrig";
    begin
        Start('L_LMTrig_InvOK_SNo', 2, Row);
        Observer.Observe('L_LMTrig_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMTrig")));
        Observer.Expect('L_LMTrig_InvOK_SNo|INV', 'done');
        Observer.Expect('L_LMTrig_InvOK_SNo|RET', 'LookupOK');
        Start('L_LMTrig_InvOK_VNo', 2, Row);
        Observer.Observe('L_LMTrig_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMTrig_InvOK_VNo|INV', 'done');
        Observer.Expect('L_LMTrig_InvOK_VNo|RET', 'OK');
        Start('L_LMTrig_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_LMTrig_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_LMTrig_InvOK_VLM|INV', 'done');
        Observer.Expect('L_LMTrig_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeCancel')]
    procedure LMTrig_InvokeCancel()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMTrig";
        Pg2: Page "PGA BX L LMTrig";
    begin
        Start('L_LMTrig_InvCA_SNo', 2, Row);
        Observer.Observe('L_LMTrig_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMTrig")));
        Observer.Expect('L_LMTrig_InvCA_SNo|INV', 'done');
        Observer.Expect('L_LMTrig_InvCA_SNo|RET', 'LookupCancel');
        Start('L_LMTrig_InvCA_VNo', 2, Row);
        Observer.Observe('L_LMTrig_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMTrig_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('L_LMTrig_InvCA_VNo|RET', 'OK');
        Start('L_LMTrig_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_LMTrig_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_LMTrig_InvCA_VLM|INV', 'done');
        Observer.Expect('L_LMTrig_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeOK')]
    procedure LMOff_InvokeOK()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMOff";
        Pg2: Page "PGA BX L LMOff";
    begin
        Start('L_LMOff_InvOK_SNo', 2, Row);
        Observer.Observe('L_LMOff_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMOff")));
        Observer.Expect('L_LMOff_InvOK_SNo|INV', 'done');
        Observer.Expect('L_LMOff_InvOK_SNo|RET', 'LookupOK');
        Start('L_LMOff_InvOK_VNo', 2, Row);
        Observer.Observe('L_LMOff_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMOff_InvOK_VNo|INV', 'done');
        Observer.Expect('L_LMOff_InvOK_VNo|RET', 'OK');
        Start('L_LMOff_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_LMOff_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_LMOff_InvOK_VLM|INV', 'done');
        Observer.Expect('L_LMOff_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeCancel')]
    procedure LMOff_InvokeCancel()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L LMOff";
        Pg2: Page "PGA BX L LMOff";
    begin
        Start('L_LMOff_InvCA_SNo', 2, Row);
        Observer.Observe('L_LMOff_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX L LMOff")));
        Observer.Expect('L_LMOff_InvCA_SNo|INV', 'done');
        Observer.Expect('L_LMOff_InvCA_SNo|RET', 'LookupCancel');
        Start('L_LMOff_InvCA_VNo', 2, Row);
        Observer.Observe('L_LMOff_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_LMOff_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('L_LMOff_InvCA_VNo|RET', 'OK');
        Start('L_LMOff_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_LMOff_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_LMOff_InvCA_VLM|INV', 'done');
        Observer.Expect('L_LMOff_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeOK')]
    procedure Plain_InvokeOK()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Plain";
        Pg2: Page "PGA BX L Plain";
    begin
        Start('L_Plain_InvOK0_SNo', 0, Row);
        Observer.Observe('L_Plain_InvOK0_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Plain_InvOK0_SNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('L_Plain_InvOK0_SNo|RET', 'LookupCancel');
        Start('L_Plain_InvOK0_VNo', 0, Row);
        Observer.Observe('L_Plain_InvOK0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_Plain_InvOK0_VNo|INV', 'done');
        Observer.Expect('L_Plain_InvOK0_VNo|RET', 'OK');
        Start('L_Plain_InvOK0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_Plain_InvOK0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_Plain_InvOK0_VLM|INV', 'ERR TestActionNotFound');
        Observer.Expect('L_Plain_InvOK0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeCancel')]
    procedure Plain_InvokeCancel()
    var
        Row: Record "PGA BX L Row";
        Pg1: Page "PGA BX L Plain";
        Pg2: Page "PGA BX L Plain";
    begin
        Start('L_Plain_InvCA0_SNo', 0, Row);
        Observer.Observe('L_Plain_InvCA0_SNo|RET', Format(Page.RunModal(Page::"PGA BX L Plain")));
        Observer.Expect('L_Plain_InvCA0_SNo|INV', 'done');
        Observer.Expect('L_Plain_InvCA0_SNo|RET', 'LookupCancel');
        Start('L_Plain_InvCA0_VNo', 0, Row);
        Observer.Observe('L_Plain_InvCA0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('L_Plain_InvCA0_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('L_Plain_InvCA0_VNo|RET', 'OK');
        Start('L_Plain_InvCA0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('L_Plain_InvCA0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('L_Plain_InvCA0_VLM|INV', 'done');
        Observer.Expect('L_Plain_InvCA0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PGA BX L Plain")
    var
        Enabled: Boolean;
    begin
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_NoEdit(var P: TestPage "PGA BX L NoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_CurrNoEdit(var P: TestPage "PGA BX L CurrNoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig(var P: TestPage "PGA BX L LMTrig")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "PGA BX L Temp")
    var
        Enabled: Boolean;
    begin
        if TryOK_Temp(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Temp(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Ext(var P: TestPage "PGA BX L Ext")
    var
        Enabled: Boolean;
    begin
        if TryOK_Ext(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Ext(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_New(var P: TestPage "PGA BX L Plain")
    var
        Enabled: Boolean;
    begin
        P.New();
        P."Code".SetValue('Z');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff(var P: TestPage "PGA BX L LMOff")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_Filtered(var P: TestPage "PGA BX L Plain")
    var
        Enabled: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_TempE(var P: TestPage "PGA BX L TempE")
    var
        Enabled: Boolean;
    begin
        if TryOK_TempE(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_TempE(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeOK(var P: TestPage "PGA BX L LMTrig")
    begin
        if TryInvokeOK_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeCancel(var P: TestPage "PGA BX L LMTrig")
    begin
        if TryInvokeCancel_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeOK(var P: TestPage "PGA BX L LMOff")
    begin
        if TryInvokeOK_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeCancel(var P: TestPage "PGA BX L LMOff")
    begin
        if TryInvokeCancel_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeOK(var P: TestPage "PGA BX L Plain")
    begin
        if TryInvokeOK_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeCancel(var P: TestPage "PGA BX L Plain")
    begin
        if TryInvokeCancel_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryOK_Plain(var P: TestPage "PGA BX L Plain"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Plain(var P: TestPage "PGA BX L Plain"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_NoEdit(var P: TestPage "PGA BX L NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_NoEdit(var P: TestPage "PGA BX L NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_CurrNoEdit(var P: TestPage "PGA BX L CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_CurrNoEdit(var P: TestPage "PGA BX L CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMTrig(var P: TestPage "PGA BX L LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMTrig(var P: TestPage "PGA BX L LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Temp(var P: TestPage "PGA BX L Temp"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Temp(var P: TestPage "PGA BX L Temp"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Ext(var P: TestPage "PGA BX L Ext"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Ext(var P: TestPage "PGA BX L Ext"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMOff(var P: TestPage "PGA BX L LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMOff(var P: TestPage "PGA BX L LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_TempE(var P: TestPage "PGA BX L TempE"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_TempE(var P: TestPage "PGA BX L TempE"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMTrig(var P: TestPage "PGA BX L LMTrig")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMTrig(var P: TestPage "PGA BX L LMTrig")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMOff(var P: TestPage "PGA BX L LMOff")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMOff(var P: TestPage "PGA BX L LMOff")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_Plain(var P: TestPage "PGA BX L Plain")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_Plain(var P: TestPage "PGA BX L Plain")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 67028 "PGA BX C Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cell: Text;

    local procedure Start(NewCell: Text; Rows: Integer; var Row: Record "PGA BX C Row")
    var
        I: Integer;
    begin
        Cell := NewCell;
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain()
    var
        Row: Record "PGA BX C Row";
        Pg6: Page "PGA BX C Plain";
        Pg7: Page "PGA BX C Plain";
        Pg8: Page "PGA BX C Plain";
        Pg9: Page "PGA BX C Plain";
        Pg13: Page "PGA BX C Plain";
        Pg14: Page "PGA BX C Plain";
        Pg15: Page "PGA BX C Plain";
        Pg18: Page "PGA BX C Plain";
        Pg20: Page "PGA BX C Plain";
        Pg21: Page "PGA BX C Plain";
    begin
        Start('C_Plain_SRec_Used', 2, Row);
        Observer.Observe('C_Plain_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX C Plain", Row)));
        Observer.Expect('C_Plain_SRec_Used|OK', 'true');
        Observer.Expect('C_Plain_SRec_Used|CA', 'true');
        Observer.Expect('C_Plain_SRec_Used|RET', 'LookupCancel');
        Start('C_Plain_SRec_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX C Plain", Row);
        Observer.Expect('C_Plain_SRec_Stmt|OK', 'true');
        Observer.Expect('C_Plain_SRec_Stmt|CA', 'ERR TestActionNotFound');
        Start('C_Plain_SNo_Used', 2, Row);
        Observer.Observe('C_Plain_SNo_Used|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Plain_SNo_Used|OK', 'true');
        Observer.Expect('C_Plain_SNo_Used|CA', 'true');
        Observer.Expect('C_Plain_SNo_Used|RET', 'LookupCancel');
        Start('C_Plain_SNo_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX C Plain");
        Observer.Expect('C_Plain_SNo_Stmt|OK', 'true');
        Observer.Expect('C_Plain_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('C_Plain_SId0_Used', 2, Row);
        Observer.Observe('C_Plain_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('C_Plain_SId0_Used|OK', 'true');
        Observer.Expect('C_Plain_SId0_Used|CA', 'true');
        Observer.Expect('C_Plain_SId0_Used|RET', 'LookupCancel');
        Start('C_Plain_SId0_Stmt', 2, Row);
        Page.RunModal(0, Row);
        Observer.Expect('C_Plain_SId0_Stmt|OK', 'true');
        Observer.Expect('C_Plain_SId0_Stmt|CA', 'ERR TestActionNotFound');
        Start('C_Plain_VNo_Used', 2, Row);
        Observer.Observe('C_Plain_VNo_Used|RET', Format(Pg6.RunModal()));
        Observer.Expect('C_Plain_VNo_Used|OK', 'true');
        Observer.Expect('C_Plain_VNo_Used|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Plain_VNo_Used|RET', 'OK');
        Start('C_Plain_VNo_Stmt', 2, Row);
        Pg7.RunModal();
        Observer.Expect('C_Plain_VNo_Stmt|OK', 'true');
        Observer.Expect('C_Plain_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('C_Plain_VLM_Used', 2, Row);
        Pg8.LookupMode(true);
        Observer.Observe('C_Plain_VLM_Used|RET', Format(Pg8.RunModal()));
        Observer.Expect('C_Plain_VLM_Used|OK', 'true');
        Observer.Expect('C_Plain_VLM_Used|CA', 'true');
        Observer.Expect('C_Plain_VLM_Used|RET', 'LookupCancel');
        Start('C_Plain_VLM_Stmt', 2, Row);
        Pg9.LookupMode(true);
        Pg9.RunModal();
        Observer.Expect('C_Plain_VLM_Stmt|OK', 'true');
        Observer.Expect('C_Plain_VLM_Stmt|CA', 'true');
        Start('C_Rows0_SNo', 0, Row);
        Observer.Observe('C_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_SNo|CA', 'true');
        Observer.Expect('C_Rows0_SNo|RET', 'LookupCancel');
        Start('C_Rows1_SNo', 1, Row);
        Observer.Observe('C_Rows1_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Rows1_SNo|OK', 'true');
        Observer.Expect('C_Rows1_SNo|CA', 'true');
        Observer.Expect('C_Rows1_SNo|RET', 'LookupCancel');
        Start('C_Rows50_SNo', 50, Row);
        Observer.Observe('C_Rows50_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Rows50_SNo|OK', 'true');
        Observer.Expect('C_Rows50_SNo|CA', 'true');
        Observer.Expect('C_Rows50_SNo|RET', 'LookupCancel');
        Start('C_Rows0_VNo', 0, Row);
        Observer.Observe('C_Rows0_VNo|RET', Format(Pg13.RunModal()));
        Observer.Expect('C_Rows0_VNo|OK', 'true');
        Observer.Expect('C_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_VNo|RET', 'OK');
        Start('C_Rows1_VNo', 1, Row);
        Observer.Observe('C_Rows1_VNo|RET', Format(Pg14.RunModal()));
        Observer.Expect('C_Rows1_VNo|OK', 'true');
        Observer.Expect('C_Rows1_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows1_VNo|RET', 'OK');
        Start('C_Rows50_VNo', 50, Row);
        Observer.Observe('C_Rows50_VNo|RET', Format(Pg15.RunModal()));
        Observer.Expect('C_Rows50_VNo|OK', 'true');
        Observer.Expect('C_Rows50_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows50_VNo|RET', 'OK');
        Start('C_Rows0_SRec_Used', 0, Row);
        Observer.Observe('C_Rows0_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX C Plain", Row)));
        Observer.Expect('C_Rows0_SRec_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_SRec_Used|CA', 'true');
        Observer.Expect('C_Rows0_SRec_Used|RET', 'LookupCancel');
        Start('C_Rows0_SId0_Used', 0, Row);
        Observer.Observe('C_Rows0_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('C_Rows0_SId0_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_SId0_Used|CA', 'true');
        Observer.Expect('C_Rows0_SId0_Used|RET', 'LookupCancel');
        Start('C_Rows0_VLM_Used', 0, Row);
        Pg18.LookupMode(true);
        Observer.Observe('C_Rows0_VLM_Used|RET', Format(Pg18.RunModal()));
        Observer.Expect('C_Rows0_VLM_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_VLM_Used|CA', 'true');
        Observer.Expect('C_Rows0_VLM_Used|RET', 'LookupCancel');
        Start('C_Rows0_SNo_Stmt', 0, Row);
        Page.RunModal(Page::"PGA BX C Plain");
        Observer.Expect('C_Rows0_SNo_Stmt|OK', 'true');
        Observer.Expect('C_Rows0_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('C_Rows0_VLM_Stmt', 0, Row);
        Pg20.LookupMode(true);
        Pg20.RunModal();
        Observer.Expect('C_Rows0_VLM_Stmt|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Rows0_VLM_Stmt|CA', 'true');
        Start('C_Rows0_VNo_Stmt', 0, Row);
        Pg21.RunModal();
        Observer.Expect('C_Rows0_VNo_Stmt|OK', 'true');
        Observer.Expect('C_Rows0_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_NoEdit')]
    procedure NoEdit()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C NoEdit";
    begin
        Start('C_NoEdit_SNo', 2, Row);
        Observer.Observe('C_NoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX C NoEdit")));
        Observer.Expect('C_NoEdit_SNo|OK', 'true');
        Observer.Expect('C_NoEdit_SNo|CA', 'true');
        Observer.Expect('C_NoEdit_SNo|RET', 'LookupCancel');
        Start('C_NoEdit_VNo', 2, Row);
        Observer.Observe('C_NoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_NoEdit_VNo|OK', 'true');
        Observer.Expect('C_NoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_NoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_CurrNoEdit')]
    procedure CurrNoEdit()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C CurrNoEdit";
    begin
        Start('C_CurrNoEdit_SNo', 2, Row);
        Observer.Observe('C_CurrNoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX C CurrNoEdit")));
        Observer.Expect('C_CurrNoEdit_SNo|OK', 'true');
        Observer.Expect('C_CurrNoEdit_SNo|CA', 'true');
        Observer.Expect('C_CurrNoEdit_SNo|RET', 'LookupCancel');
        Start('C_CurrNoEdit_VNo', 2, Row);
        Observer.Observe('C_CurrNoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_CurrNoEdit_VNo|OK', 'true');
        Observer.Expect('C_CurrNoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_CurrNoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig')]
    procedure LMTrig()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMTrig";
        Pg3: Page "PGA BX C LMTrig";
        Pg5: Page "PGA BX C LMTrig";
        Pg6: Page "PGA BX C LMTrig";
    begin
        Start('C_LMTrig_SNo', 2, Row);
        Observer.Observe('C_LMTrig_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMTrig")));
        Observer.Expect('C_LMTrig_SNo|OK', 'true');
        Observer.Expect('C_LMTrig_SNo|CA', 'true');
        Observer.Expect('C_LMTrig_SNo|RET', 'LookupCancel');
        Start('C_LMTrig_VNo', 2, Row);
        Observer.Observe('C_LMTrig_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMTrig_VNo|OK', 'true');
        Observer.Expect('C_LMTrig_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_LMTrig_VNo|RET', 'OK');
        Start('C_LMTrig_SStmt', 2, Row);
        Page.RunModal(Page::"PGA BX C LMTrig");
        Observer.Expect('C_LMTrig_SStmt|OK', 'true');
        Observer.Expect('C_LMTrig_SStmt|CA', 'ERR TestActionNotFound');
        Start('C_LMTrig_VLM', 2, Row);
        Pg3.LookupMode(true);
        Observer.Observe('C_LMTrig_VLM|RET', Format(Pg3.RunModal()));
        Observer.Expect('C_LMTrig_VLM|OK', 'true');
        Observer.Expect('C_LMTrig_VLM|CA', 'true');
        Observer.Expect('C_LMTrig_VLM|RET', 'LookupCancel');
        Start('C_LMTrig_Rows0_SNo', 0, Row);
        Observer.Observe('C_LMTrig_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMTrig")));
        Observer.Expect('C_LMTrig_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_LMTrig_Rows0_SNo|CA', 'true');
        Observer.Expect('C_LMTrig_Rows0_SNo|RET', 'LookupCancel');
        Start('C_LMTrig_Rows0_VNo', 0, Row);
        Observer.Observe('C_LMTrig_Rows0_VNo|RET', Format(Pg5.RunModal()));
        Observer.Expect('C_LMTrig_Rows0_VNo|OK', 'true');
        Observer.Expect('C_LMTrig_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_LMTrig_Rows0_VNo|RET', 'OK');
        Start('C_LMTrig_Rows0_VLM', 0, Row);
        Pg6.LookupMode(true);
        Observer.Observe('C_LMTrig_Rows0_VLM|RET', Format(Pg6.RunModal()));
        Observer.Expect('C_LMTrig_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_LMTrig_Rows0_VLM|CA', 'true');
        Observer.Expect('C_LMTrig_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Temp()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Temp";
    begin
        Start('C_Temp_SNo', 2, Row);
        Observer.Observe('C_Temp_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Temp")));
        Observer.Expect('C_Temp_SNo|OK', 'true');
        Observer.Expect('C_Temp_SNo|CA', 'true');
        Observer.Expect('C_Temp_SNo|RET', 'LookupCancel');
        Start('C_Temp_VNo', 2, Row);
        Observer.Observe('C_Temp_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_Temp_VNo|OK', 'true');
        Observer.Expect('C_Temp_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Temp_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Ext')]
    procedure Ext()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Ext";
    begin
        Start('C_Ext_SNo', 2, Row);
        Observer.Observe('C_Ext_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Ext")));
        Observer.Expect('C_Ext_SNo|OK', 'true');
        Observer.Expect('C_Ext_SNo|CA', 'true');
        Observer.Expect('C_Ext_SNo|RET', 'LookupCancel');
        Start('C_Ext_VNo', 2, Row);
        Observer.Observe('C_Ext_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_Ext_VNo|OK', 'true');
        Observer.Expect('C_Ext_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Ext_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_New')]
    procedure Plain_New()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Plain";
        Pg3: Page "PGA BX C Plain";
        Pg4: Page "PGA BX C Plain";
    begin
        Start('C_NewRec_SNo', 2, Row);
        Observer.Observe('C_NewRec_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_NewRec_SNo|OK', 'true');
        Observer.Expect('C_NewRec_SNo|CA', 'true');
        Observer.Expect('C_NewRec_SNo|RET', 'LookupCancel');
        Start('C_NewRec_VNo', 2, Row);
        Observer.Observe('C_NewRec_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_NewRec_VNo|OK', 'true');
        Observer.Expect('C_NewRec_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_NewRec_VNo|RET', 'OK');
        Start('C_NewRecEmpty_SNo', 0, Row);
        Observer.Observe('C_NewRecEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_NewRecEmpty_SNo|OK', 'true');
        Observer.Expect('C_NewRecEmpty_SNo|CA', 'true');
        Observer.Expect('C_NewRecEmpty_SNo|RET', 'LookupCancel');
        Start('C_NewRecEmpty_VNo', 0, Row);
        Observer.Observe('C_NewRecEmpty_VNo|RET', Format(Pg3.RunModal()));
        Observer.Expect('C_NewRecEmpty_VNo|OK', 'true');
        Observer.Expect('C_NewRecEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_NewRecEmpty_VNo|RET', 'OK');
        Start('C_NewRecEmpty_VLM', 0, Row);
        Pg4.LookupMode(true);
        Observer.Observe('C_NewRecEmpty_VLM|RET', Format(Pg4.RunModal()));
        Observer.Expect('C_NewRecEmpty_VLM|OK', 'true');
        Observer.Expect('C_NewRecEmpty_VLM|CA', 'true');
        Observer.Expect('C_NewRecEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff')]
    procedure LMOff()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMOff";
        Pg2: Page "PGA BX C LMOff";
        Pg4: Page "PGA BX C LMOff";
        Pg5: Page "PGA BX C LMOff";
    begin
        Start('C_LMOff_SNo', 2, Row);
        Observer.Observe('C_LMOff_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMOff")));
        Observer.Expect('C_LMOff_SNo|OK', 'true');
        Observer.Expect('C_LMOff_SNo|CA', 'true');
        Observer.Expect('C_LMOff_SNo|RET', 'LookupCancel');
        Start('C_LMOff_VNo', 2, Row);
        Observer.Observe('C_LMOff_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMOff_VNo|OK', 'true');
        Observer.Expect('C_LMOff_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_LMOff_VNo|RET', 'OK');
        Start('C_LMOff_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_LMOff_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_LMOff_VLM|OK', 'true');
        Observer.Expect('C_LMOff_VLM|CA', 'true');
        Observer.Expect('C_LMOff_VLM|RET', 'LookupCancel');
        Start('C_LMOff_Rows0_SNo', 0, Row);
        Observer.Observe('C_LMOff_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMOff")));
        Observer.Expect('C_LMOff_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_LMOff_Rows0_SNo|CA', 'true');
        Observer.Expect('C_LMOff_Rows0_SNo|RET', 'LookupCancel');
        Start('C_LMOff_Rows0_VNo', 0, Row);
        Observer.Observe('C_LMOff_Rows0_VNo|RET', Format(Pg4.RunModal()));
        Observer.Expect('C_LMOff_Rows0_VNo|OK', 'true');
        Observer.Expect('C_LMOff_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_LMOff_Rows0_VNo|RET', 'OK');
        Start('C_LMOff_Rows0_VLM', 0, Row);
        Pg5.LookupMode(true);
        Observer.Observe('C_LMOff_Rows0_VLM|RET', Format(Pg5.RunModal()));
        Observer.Expect('C_LMOff_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_LMOff_Rows0_VLM|CA', 'true');
        Observer.Expect('C_LMOff_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_Filtered')]
    procedure Plain_Filtered()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Plain";
        Pg2: Page "PGA BX C Plain";
    begin
        Start('C_Filtered_SNo', 2, Row);
        Observer.Observe('C_Filtered_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Filtered_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Filtered_SNo|CA', 'true');
        Observer.Expect('C_Filtered_SNo|RET', 'LookupCancel');
        Start('C_Filtered_VNo', 2, Row);
        Observer.Observe('C_Filtered_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_Filtered_VNo|OK', 'true');
        Observer.Expect('C_Filtered_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_Filtered_VNo|RET', 'OK');
        Start('C_Filtered_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_Filtered_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_Filtered_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_Filtered_VLM|CA', 'true');
        Observer.Expect('C_Filtered_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_TempE')]
    procedure TempE()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C TempE";
        Pg2: Page "PGA BX C TempE";
    begin
        Start('C_TempEmpty_SNo', 2, Row);
        Observer.Observe('C_TempEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX C TempE")));
        Observer.Expect('C_TempEmpty_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_TempEmpty_SNo|CA', 'true');
        Observer.Expect('C_TempEmpty_SNo|RET', 'LookupCancel');
        Start('C_TempEmpty_VNo', 2, Row);
        Observer.Observe('C_TempEmpty_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_TempEmpty_VNo|OK', 'true');
        Observer.Expect('C_TempEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('C_TempEmpty_VNo|RET', 'OK');
        Start('C_TempEmpty_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_TempEmpty_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_TempEmpty_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('C_TempEmpty_VLM|CA', 'true');
        Observer.Expect('C_TempEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeOK')]
    procedure LMTrig_InvokeOK()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMTrig";
        Pg2: Page "PGA BX C LMTrig";
    begin
        Start('C_LMTrig_InvOK_SNo', 2, Row);
        Observer.Observe('C_LMTrig_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMTrig")));
        Observer.Expect('C_LMTrig_InvOK_SNo|INV', 'done');
        Observer.Expect('C_LMTrig_InvOK_SNo|RET', 'LookupOK');
        Start('C_LMTrig_InvOK_VNo', 2, Row);
        Observer.Observe('C_LMTrig_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMTrig_InvOK_VNo|INV', 'done');
        Observer.Expect('C_LMTrig_InvOK_VNo|RET', 'OK');
        Start('C_LMTrig_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_LMTrig_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_LMTrig_InvOK_VLM|INV', 'done');
        Observer.Expect('C_LMTrig_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeCancel')]
    procedure LMTrig_InvokeCancel()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMTrig";
        Pg2: Page "PGA BX C LMTrig";
    begin
        Start('C_LMTrig_InvCA_SNo', 2, Row);
        Observer.Observe('C_LMTrig_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMTrig")));
        Observer.Expect('C_LMTrig_InvCA_SNo|INV', 'done');
        Observer.Expect('C_LMTrig_InvCA_SNo|RET', 'LookupCancel');
        Start('C_LMTrig_InvCA_VNo', 2, Row);
        Observer.Observe('C_LMTrig_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMTrig_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('C_LMTrig_InvCA_VNo|RET', 'OK');
        Start('C_LMTrig_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_LMTrig_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_LMTrig_InvCA_VLM|INV', 'done');
        Observer.Expect('C_LMTrig_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeOK')]
    procedure LMOff_InvokeOK()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMOff";
        Pg2: Page "PGA BX C LMOff";
    begin
        Start('C_LMOff_InvOK_SNo', 2, Row);
        Observer.Observe('C_LMOff_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMOff")));
        Observer.Expect('C_LMOff_InvOK_SNo|INV', 'done');
        Observer.Expect('C_LMOff_InvOK_SNo|RET', 'LookupOK');
        Start('C_LMOff_InvOK_VNo', 2, Row);
        Observer.Observe('C_LMOff_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMOff_InvOK_VNo|INV', 'done');
        Observer.Expect('C_LMOff_InvOK_VNo|RET', 'OK');
        Start('C_LMOff_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_LMOff_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_LMOff_InvOK_VLM|INV', 'done');
        Observer.Expect('C_LMOff_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeCancel')]
    procedure LMOff_InvokeCancel()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C LMOff";
        Pg2: Page "PGA BX C LMOff";
    begin
        Start('C_LMOff_InvCA_SNo', 2, Row);
        Observer.Observe('C_LMOff_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX C LMOff")));
        Observer.Expect('C_LMOff_InvCA_SNo|INV', 'done');
        Observer.Expect('C_LMOff_InvCA_SNo|RET', 'LookupCancel');
        Start('C_LMOff_InvCA_VNo', 2, Row);
        Observer.Observe('C_LMOff_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_LMOff_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('C_LMOff_InvCA_VNo|RET', 'OK');
        Start('C_LMOff_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_LMOff_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_LMOff_InvCA_VLM|INV', 'done');
        Observer.Expect('C_LMOff_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeOK')]
    procedure Plain_InvokeOK()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Plain";
        Pg2: Page "PGA BX C Plain";
    begin
        Start('C_Plain_InvOK0_SNo', 0, Row);
        Observer.Observe('C_Plain_InvOK0_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Plain_InvOK0_SNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('C_Plain_InvOK0_SNo|RET', 'LookupCancel');
        Start('C_Plain_InvOK0_VNo', 0, Row);
        Observer.Observe('C_Plain_InvOK0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_Plain_InvOK0_VNo|INV', 'done');
        Observer.Expect('C_Plain_InvOK0_VNo|RET', 'OK');
        Start('C_Plain_InvOK0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_Plain_InvOK0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_Plain_InvOK0_VLM|INV', 'ERR TestActionNotFound');
        Observer.Expect('C_Plain_InvOK0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeCancel')]
    procedure Plain_InvokeCancel()
    var
        Row: Record "PGA BX C Row";
        Pg1: Page "PGA BX C Plain";
        Pg2: Page "PGA BX C Plain";
    begin
        Start('C_Plain_InvCA0_SNo', 0, Row);
        Observer.Observe('C_Plain_InvCA0_SNo|RET', Format(Page.RunModal(Page::"PGA BX C Plain")));
        Observer.Expect('C_Plain_InvCA0_SNo|INV', 'done');
        Observer.Expect('C_Plain_InvCA0_SNo|RET', 'LookupCancel');
        Start('C_Plain_InvCA0_VNo', 0, Row);
        Observer.Observe('C_Plain_InvCA0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('C_Plain_InvCA0_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('C_Plain_InvCA0_VNo|RET', 'OK');
        Start('C_Plain_InvCA0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('C_Plain_InvCA0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('C_Plain_InvCA0_VLM|INV', 'done');
        Observer.Expect('C_Plain_InvCA0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PGA BX C Plain")
    var
        Enabled: Boolean;
    begin
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_NoEdit(var P: TestPage "PGA BX C NoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_CurrNoEdit(var P: TestPage "PGA BX C CurrNoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig(var P: TestPage "PGA BX C LMTrig")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "PGA BX C Temp")
    var
        Enabled: Boolean;
    begin
        if TryOK_Temp(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Temp(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Ext(var P: TestPage "PGA BX C Ext")
    var
        Enabled: Boolean;
    begin
        if TryOK_Ext(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Ext(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_New(var P: TestPage "PGA BX C Plain")
    var
        Enabled: Boolean;
    begin
        P.New();
        P."Code".SetValue('Z');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff(var P: TestPage "PGA BX C LMOff")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_Filtered(var P: TestPage "PGA BX C Plain")
    var
        Enabled: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_TempE(var P: TestPage "PGA BX C TempE")
    var
        Enabled: Boolean;
    begin
        if TryOK_TempE(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_TempE(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeOK(var P: TestPage "PGA BX C LMTrig")
    begin
        if TryInvokeOK_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeCancel(var P: TestPage "PGA BX C LMTrig")
    begin
        if TryInvokeCancel_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeOK(var P: TestPage "PGA BX C LMOff")
    begin
        if TryInvokeOK_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeCancel(var P: TestPage "PGA BX C LMOff")
    begin
        if TryInvokeCancel_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeOK(var P: TestPage "PGA BX C Plain")
    begin
        if TryInvokeOK_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeCancel(var P: TestPage "PGA BX C Plain")
    begin
        if TryInvokeCancel_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryOK_Plain(var P: TestPage "PGA BX C Plain"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Plain(var P: TestPage "PGA BX C Plain"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_NoEdit(var P: TestPage "PGA BX C NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_NoEdit(var P: TestPage "PGA BX C NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_CurrNoEdit(var P: TestPage "PGA BX C CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_CurrNoEdit(var P: TestPage "PGA BX C CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMTrig(var P: TestPage "PGA BX C LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMTrig(var P: TestPage "PGA BX C LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Temp(var P: TestPage "PGA BX C Temp"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Temp(var P: TestPage "PGA BX C Temp"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Ext(var P: TestPage "PGA BX C Ext"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Ext(var P: TestPage "PGA BX C Ext"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMOff(var P: TestPage "PGA BX C LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMOff(var P: TestPage "PGA BX C LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_TempE(var P: TestPage "PGA BX C TempE"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_TempE(var P: TestPage "PGA BX C TempE"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMTrig(var P: TestPage "PGA BX C LMTrig")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMTrig(var P: TestPage "PGA BX C LMTrig")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMOff(var P: TestPage "PGA BX C LMOff")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMOff(var P: TestPage "PGA BX C LMOff")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_Plain(var P: TestPage "PGA BX C Plain")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_Plain(var P: TestPage "PGA BX C Plain")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 67029 "PGA BX W Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cell: Text;

    local procedure Start(NewCell: Text; Rows: Integer; var Row: Record "PGA BX W Row")
    var
        I: Integer;
    begin
        Cell := NewCell;
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain()
    var
        Row: Record "PGA BX W Row";
        Pg6: Page "PGA BX W Plain";
        Pg7: Page "PGA BX W Plain";
        Pg8: Page "PGA BX W Plain";
        Pg9: Page "PGA BX W Plain";
        Pg13: Page "PGA BX W Plain";
        Pg14: Page "PGA BX W Plain";
        Pg15: Page "PGA BX W Plain";
        Pg18: Page "PGA BX W Plain";
        Pg20: Page "PGA BX W Plain";
        Pg21: Page "PGA BX W Plain";
    begin
        Start('W_Plain_SRec_Used', 2, Row);
        Observer.Observe('W_Plain_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX W Plain", Row)));
        Observer.Expect('W_Plain_SRec_Used|OK', 'true');
        Observer.Expect('W_Plain_SRec_Used|CA', 'true');
        Observer.Expect('W_Plain_SRec_Used|RET', 'LookupCancel');
        Start('W_Plain_SRec_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX W Plain", Row);
        Observer.Expect('W_Plain_SRec_Stmt|OK', 'true');
        Observer.Expect('W_Plain_SRec_Stmt|CA', 'ERR TestActionNotFound');
        Start('W_Plain_SNo_Used', 2, Row);
        Observer.Observe('W_Plain_SNo_Used|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Plain_SNo_Used|OK', 'true');
        Observer.Expect('W_Plain_SNo_Used|CA', 'true');
        Observer.Expect('W_Plain_SNo_Used|RET', 'LookupCancel');
        Start('W_Plain_SNo_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX W Plain");
        Observer.Expect('W_Plain_SNo_Stmt|OK', 'true');
        Observer.Expect('W_Plain_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('W_Plain_SId0_Used', 2, Row);
        Observer.Observe('W_Plain_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('W_Plain_SId0_Used|OK', 'true');
        Observer.Expect('W_Plain_SId0_Used|CA', 'true');
        Observer.Expect('W_Plain_SId0_Used|RET', 'LookupCancel');
        Start('W_Plain_SId0_Stmt', 2, Row);
        Page.RunModal(0, Row);
        Observer.Expect('W_Plain_SId0_Stmt|OK', 'true');
        Observer.Expect('W_Plain_SId0_Stmt|CA', 'ERR TestActionNotFound');
        Start('W_Plain_VNo_Used', 2, Row);
        Observer.Observe('W_Plain_VNo_Used|RET', Format(Pg6.RunModal()));
        Observer.Expect('W_Plain_VNo_Used|OK', 'true');
        Observer.Expect('W_Plain_VNo_Used|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Plain_VNo_Used|RET', 'OK');
        Start('W_Plain_VNo_Stmt', 2, Row);
        Pg7.RunModal();
        Observer.Expect('W_Plain_VNo_Stmt|OK', 'true');
        Observer.Expect('W_Plain_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('W_Plain_VLM_Used', 2, Row);
        Pg8.LookupMode(true);
        Observer.Observe('W_Plain_VLM_Used|RET', Format(Pg8.RunModal()));
        Observer.Expect('W_Plain_VLM_Used|OK', 'true');
        Observer.Expect('W_Plain_VLM_Used|CA', 'true');
        Observer.Expect('W_Plain_VLM_Used|RET', 'LookupCancel');
        Start('W_Plain_VLM_Stmt', 2, Row);
        Pg9.LookupMode(true);
        Pg9.RunModal();
        Observer.Expect('W_Plain_VLM_Stmt|OK', 'true');
        Observer.Expect('W_Plain_VLM_Stmt|CA', 'true');
        Start('W_Rows0_SNo', 0, Row);
        Observer.Observe('W_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Rows0_SNo|OK', 'true');
        Observer.Expect('W_Rows0_SNo|CA', 'true');
        Observer.Expect('W_Rows0_SNo|RET', 'LookupCancel');
        Start('W_Rows1_SNo', 1, Row);
        Observer.Observe('W_Rows1_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Rows1_SNo|OK', 'true');
        Observer.Expect('W_Rows1_SNo|CA', 'true');
        Observer.Expect('W_Rows1_SNo|RET', 'LookupCancel');
        Start('W_Rows50_SNo', 50, Row);
        Observer.Observe('W_Rows50_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Rows50_SNo|OK', 'true');
        Observer.Expect('W_Rows50_SNo|CA', 'true');
        Observer.Expect('W_Rows50_SNo|RET', 'LookupCancel');
        Start('W_Rows0_VNo', 0, Row);
        Observer.Observe('W_Rows0_VNo|RET', Format(Pg13.RunModal()));
        Observer.Expect('W_Rows0_VNo|OK', 'true');
        Observer.Expect('W_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Rows0_VNo|RET', 'OK');
        Start('W_Rows1_VNo', 1, Row);
        Observer.Observe('W_Rows1_VNo|RET', Format(Pg14.RunModal()));
        Observer.Expect('W_Rows1_VNo|OK', 'true');
        Observer.Expect('W_Rows1_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Rows1_VNo|RET', 'OK');
        Start('W_Rows50_VNo', 50, Row);
        Observer.Observe('W_Rows50_VNo|RET', Format(Pg15.RunModal()));
        Observer.Expect('W_Rows50_VNo|OK', 'true');
        Observer.Expect('W_Rows50_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Rows50_VNo|RET', 'OK');
        Start('W_Rows0_SRec_Used', 0, Row);
        Observer.Observe('W_Rows0_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX W Plain", Row)));
        Observer.Expect('W_Rows0_SRec_Used|OK', 'true');
        Observer.Expect('W_Rows0_SRec_Used|CA', 'true');
        Observer.Expect('W_Rows0_SRec_Used|RET', 'LookupCancel');
        Start('W_Rows0_SId0_Used', 0, Row);
        Observer.Observe('W_Rows0_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('W_Rows0_SId0_Used|OK', 'true');
        Observer.Expect('W_Rows0_SId0_Used|CA', 'true');
        Observer.Expect('W_Rows0_SId0_Used|RET', 'LookupCancel');
        Start('W_Rows0_VLM_Used', 0, Row);
        Pg18.LookupMode(true);
        Observer.Observe('W_Rows0_VLM_Used|RET', Format(Pg18.RunModal()));
        Observer.Expect('W_Rows0_VLM_Used|OK', 'true');
        Observer.Expect('W_Rows0_VLM_Used|CA', 'true');
        Observer.Expect('W_Rows0_VLM_Used|RET', 'LookupCancel');
        Start('W_Rows0_SNo_Stmt', 0, Row);
        Page.RunModal(Page::"PGA BX W Plain");
        Observer.Expect('W_Rows0_SNo_Stmt|OK', 'true');
        Observer.Expect('W_Rows0_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('W_Rows0_VLM_Stmt', 0, Row);
        Pg20.LookupMode(true);
        Pg20.RunModal();
        Observer.Expect('W_Rows0_VLM_Stmt|OK', 'true');
        Observer.Expect('W_Rows0_VLM_Stmt|CA', 'true');
        Start('W_Rows0_VNo_Stmt', 0, Row);
        Pg21.RunModal();
        Observer.Expect('W_Rows0_VNo_Stmt|OK', 'true');
        Observer.Expect('W_Rows0_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_NoEdit')]
    procedure NoEdit()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W NoEdit";
    begin
        Start('W_NoEdit_SNo', 2, Row);
        Observer.Observe('W_NoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX W NoEdit")));
        Observer.Expect('W_NoEdit_SNo|OK', 'true');
        Observer.Expect('W_NoEdit_SNo|CA', 'true');
        Observer.Expect('W_NoEdit_SNo|RET', 'LookupCancel');
        Start('W_NoEdit_VNo', 2, Row);
        Observer.Observe('W_NoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_NoEdit_VNo|OK', 'true');
        Observer.Expect('W_NoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_NoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_CurrNoEdit')]
    procedure CurrNoEdit()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W CurrNoEdit";
    begin
        Start('W_CurrNoEdit_SNo', 2, Row);
        Observer.Observe('W_CurrNoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX W CurrNoEdit")));
        Observer.Expect('W_CurrNoEdit_SNo|OK', 'true');
        Observer.Expect('W_CurrNoEdit_SNo|CA', 'true');
        Observer.Expect('W_CurrNoEdit_SNo|RET', 'LookupCancel');
        Start('W_CurrNoEdit_VNo', 2, Row);
        Observer.Observe('W_CurrNoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_CurrNoEdit_VNo|OK', 'true');
        Observer.Expect('W_CurrNoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_CurrNoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig')]
    procedure LMTrig()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMTrig";
        Pg3: Page "PGA BX W LMTrig";
        Pg5: Page "PGA BX W LMTrig";
        Pg6: Page "PGA BX W LMTrig";
    begin
        Start('W_LMTrig_SNo', 2, Row);
        Observer.Observe('W_LMTrig_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMTrig")));
        Observer.Expect('W_LMTrig_SNo|OK', 'true');
        Observer.Expect('W_LMTrig_SNo|CA', 'true');
        Observer.Expect('W_LMTrig_SNo|RET', 'LookupCancel');
        Start('W_LMTrig_VNo', 2, Row);
        Observer.Observe('W_LMTrig_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMTrig_VNo|OK', 'true');
        Observer.Expect('W_LMTrig_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_LMTrig_VNo|RET', 'OK');
        Start('W_LMTrig_SStmt', 2, Row);
        Page.RunModal(Page::"PGA BX W LMTrig");
        Observer.Expect('W_LMTrig_SStmt|OK', 'true');
        Observer.Expect('W_LMTrig_SStmt|CA', 'ERR TestActionNotFound');
        Start('W_LMTrig_VLM', 2, Row);
        Pg3.LookupMode(true);
        Observer.Observe('W_LMTrig_VLM|RET', Format(Pg3.RunModal()));
        Observer.Expect('W_LMTrig_VLM|OK', 'true');
        Observer.Expect('W_LMTrig_VLM|CA', 'true');
        Observer.Expect('W_LMTrig_VLM|RET', 'LookupCancel');
        Start('W_LMTrig_Rows0_SNo', 0, Row);
        Observer.Observe('W_LMTrig_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMTrig")));
        Observer.Expect('W_LMTrig_Rows0_SNo|OK', 'true');
        Observer.Expect('W_LMTrig_Rows0_SNo|CA', 'true');
        Observer.Expect('W_LMTrig_Rows0_SNo|RET', 'LookupCancel');
        Start('W_LMTrig_Rows0_VNo', 0, Row);
        Observer.Observe('W_LMTrig_Rows0_VNo|RET', Format(Pg5.RunModal()));
        Observer.Expect('W_LMTrig_Rows0_VNo|OK', 'true');
        Observer.Expect('W_LMTrig_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_LMTrig_Rows0_VNo|RET', 'OK');
        Start('W_LMTrig_Rows0_VLM', 0, Row);
        Pg6.LookupMode(true);
        Observer.Observe('W_LMTrig_Rows0_VLM|RET', Format(Pg6.RunModal()));
        Observer.Expect('W_LMTrig_Rows0_VLM|OK', 'true');
        Observer.Expect('W_LMTrig_Rows0_VLM|CA', 'true');
        Observer.Expect('W_LMTrig_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Temp()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Temp";
    begin
        Start('W_Temp_SNo', 2, Row);
        Observer.Observe('W_Temp_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Temp")));
        Observer.Expect('W_Temp_SNo|OK', 'true');
        Observer.Expect('W_Temp_SNo|CA', 'true');
        Observer.Expect('W_Temp_SNo|RET', 'LookupCancel');
        Start('W_Temp_VNo', 2, Row);
        Observer.Observe('W_Temp_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_Temp_VNo|OK', 'true');
        Observer.Expect('W_Temp_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Temp_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Ext')]
    procedure Ext()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Ext";
    begin
        Start('W_Ext_SNo', 2, Row);
        Observer.Observe('W_Ext_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Ext")));
        Observer.Expect('W_Ext_SNo|OK', 'true');
        Observer.Expect('W_Ext_SNo|CA', 'true');
        Observer.Expect('W_Ext_SNo|RET', 'LookupCancel');
        Start('W_Ext_VNo', 2, Row);
        Observer.Observe('W_Ext_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_Ext_VNo|OK', 'true');
        Observer.Expect('W_Ext_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Ext_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_New')]
    procedure Plain_New()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Plain";
        Pg3: Page "PGA BX W Plain";
        Pg4: Page "PGA BX W Plain";
    begin
        Start('W_NewRec_SNo', 2, Row);
        Observer.Observe('W_NewRec_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_NewRec_SNo|OK', 'true');
        Observer.Expect('W_NewRec_SNo|CA', 'true');
        Observer.Expect('W_NewRec_SNo|RET', 'LookupCancel');
        Start('W_NewRec_VNo', 2, Row);
        Observer.Observe('W_NewRec_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_NewRec_VNo|OK', 'true');
        Observer.Expect('W_NewRec_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_NewRec_VNo|RET', 'OK');
        Start('W_NewRecEmpty_SNo', 0, Row);
        Observer.Observe('W_NewRecEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_NewRecEmpty_SNo|OK', 'true');
        Observer.Expect('W_NewRecEmpty_SNo|CA', 'true');
        Observer.Expect('W_NewRecEmpty_SNo|RET', 'LookupCancel');
        Start('W_NewRecEmpty_VNo', 0, Row);
        Observer.Observe('W_NewRecEmpty_VNo|RET', Format(Pg3.RunModal()));
        Observer.Expect('W_NewRecEmpty_VNo|OK', 'true');
        Observer.Expect('W_NewRecEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_NewRecEmpty_VNo|RET', 'OK');
        Start('W_NewRecEmpty_VLM', 0, Row);
        Pg4.LookupMode(true);
        Observer.Observe('W_NewRecEmpty_VLM|RET', Format(Pg4.RunModal()));
        Observer.Expect('W_NewRecEmpty_VLM|OK', 'true');
        Observer.Expect('W_NewRecEmpty_VLM|CA', 'true');
        Observer.Expect('W_NewRecEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff')]
    procedure LMOff()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMOff";
        Pg2: Page "PGA BX W LMOff";
        Pg4: Page "PGA BX W LMOff";
        Pg5: Page "PGA BX W LMOff";
    begin
        Start('W_LMOff_SNo', 2, Row);
        Observer.Observe('W_LMOff_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMOff")));
        Observer.Expect('W_LMOff_SNo|OK', 'true');
        Observer.Expect('W_LMOff_SNo|CA', 'true');
        Observer.Expect('W_LMOff_SNo|RET', 'LookupCancel');
        Start('W_LMOff_VNo', 2, Row);
        Observer.Observe('W_LMOff_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMOff_VNo|OK', 'true');
        Observer.Expect('W_LMOff_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_LMOff_VNo|RET', 'OK');
        Start('W_LMOff_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_LMOff_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_LMOff_VLM|OK', 'true');
        Observer.Expect('W_LMOff_VLM|CA', 'true');
        Observer.Expect('W_LMOff_VLM|RET', 'LookupCancel');
        Start('W_LMOff_Rows0_SNo', 0, Row);
        Observer.Observe('W_LMOff_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMOff")));
        Observer.Expect('W_LMOff_Rows0_SNo|OK', 'true');
        Observer.Expect('W_LMOff_Rows0_SNo|CA', 'true');
        Observer.Expect('W_LMOff_Rows0_SNo|RET', 'LookupCancel');
        Start('W_LMOff_Rows0_VNo', 0, Row);
        Observer.Observe('W_LMOff_Rows0_VNo|RET', Format(Pg4.RunModal()));
        Observer.Expect('W_LMOff_Rows0_VNo|OK', 'true');
        Observer.Expect('W_LMOff_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_LMOff_Rows0_VNo|RET', 'OK');
        Start('W_LMOff_Rows0_VLM', 0, Row);
        Pg5.LookupMode(true);
        Observer.Observe('W_LMOff_Rows0_VLM|RET', Format(Pg5.RunModal()));
        Observer.Expect('W_LMOff_Rows0_VLM|OK', 'true');
        Observer.Expect('W_LMOff_Rows0_VLM|CA', 'true');
        Observer.Expect('W_LMOff_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_Filtered')]
    procedure Plain_Filtered()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Plain";
        Pg2: Page "PGA BX W Plain";
    begin
        Start('W_Filtered_SNo', 2, Row);
        Observer.Observe('W_Filtered_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Filtered_SNo|OK', 'true');
        Observer.Expect('W_Filtered_SNo|CA', 'true');
        Observer.Expect('W_Filtered_SNo|RET', 'LookupCancel');
        Start('W_Filtered_VNo', 2, Row);
        Observer.Observe('W_Filtered_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_Filtered_VNo|OK', 'true');
        Observer.Expect('W_Filtered_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_Filtered_VNo|RET', 'OK');
        Start('W_Filtered_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_Filtered_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_Filtered_VLM|OK', 'true');
        Observer.Expect('W_Filtered_VLM|CA', 'true');
        Observer.Expect('W_Filtered_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_TempE')]
    procedure TempE()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W TempE";
        Pg2: Page "PGA BX W TempE";
    begin
        Start('W_TempEmpty_SNo', 2, Row);
        Observer.Observe('W_TempEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX W TempE")));
        Observer.Expect('W_TempEmpty_SNo|OK', 'true');
        Observer.Expect('W_TempEmpty_SNo|CA', 'true');
        Observer.Expect('W_TempEmpty_SNo|RET', 'LookupCancel');
        Start('W_TempEmpty_VNo', 2, Row);
        Observer.Observe('W_TempEmpty_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_TempEmpty_VNo|OK', 'true');
        Observer.Expect('W_TempEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('W_TempEmpty_VNo|RET', 'OK');
        Start('W_TempEmpty_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_TempEmpty_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_TempEmpty_VLM|OK', 'true');
        Observer.Expect('W_TempEmpty_VLM|CA', 'true');
        Observer.Expect('W_TempEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeOK')]
    procedure LMTrig_InvokeOK()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMTrig";
        Pg2: Page "PGA BX W LMTrig";
    begin
        Start('W_LMTrig_InvOK_SNo', 2, Row);
        Observer.Observe('W_LMTrig_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMTrig")));
        Observer.Expect('W_LMTrig_InvOK_SNo|INV', 'done');
        Observer.Expect('W_LMTrig_InvOK_SNo|RET', 'LookupOK');
        Start('W_LMTrig_InvOK_VNo', 2, Row);
        Observer.Observe('W_LMTrig_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMTrig_InvOK_VNo|INV', 'done');
        Observer.Expect('W_LMTrig_InvOK_VNo|RET', 'OK');
        Start('W_LMTrig_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_LMTrig_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_LMTrig_InvOK_VLM|INV', 'done');
        Observer.Expect('W_LMTrig_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeCancel')]
    procedure LMTrig_InvokeCancel()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMTrig";
        Pg2: Page "PGA BX W LMTrig";
    begin
        Start('W_LMTrig_InvCA_SNo', 2, Row);
        Observer.Observe('W_LMTrig_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMTrig")));
        Observer.Expect('W_LMTrig_InvCA_SNo|INV', 'done');
        Observer.Expect('W_LMTrig_InvCA_SNo|RET', 'LookupCancel');
        Start('W_LMTrig_InvCA_VNo', 2, Row);
        Observer.Observe('W_LMTrig_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMTrig_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('W_LMTrig_InvCA_VNo|RET', 'OK');
        Start('W_LMTrig_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_LMTrig_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_LMTrig_InvCA_VLM|INV', 'done');
        Observer.Expect('W_LMTrig_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeOK')]
    procedure LMOff_InvokeOK()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMOff";
        Pg2: Page "PGA BX W LMOff";
    begin
        Start('W_LMOff_InvOK_SNo', 2, Row);
        Observer.Observe('W_LMOff_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMOff")));
        Observer.Expect('W_LMOff_InvOK_SNo|INV', 'done');
        Observer.Expect('W_LMOff_InvOK_SNo|RET', 'LookupOK');
        Start('W_LMOff_InvOK_VNo', 2, Row);
        Observer.Observe('W_LMOff_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMOff_InvOK_VNo|INV', 'done');
        Observer.Expect('W_LMOff_InvOK_VNo|RET', 'OK');
        Start('W_LMOff_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_LMOff_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_LMOff_InvOK_VLM|INV', 'done');
        Observer.Expect('W_LMOff_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeCancel')]
    procedure LMOff_InvokeCancel()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W LMOff";
        Pg2: Page "PGA BX W LMOff";
    begin
        Start('W_LMOff_InvCA_SNo', 2, Row);
        Observer.Observe('W_LMOff_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX W LMOff")));
        Observer.Expect('W_LMOff_InvCA_SNo|INV', 'done');
        Observer.Expect('W_LMOff_InvCA_SNo|RET', 'LookupCancel');
        Start('W_LMOff_InvCA_VNo', 2, Row);
        Observer.Observe('W_LMOff_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_LMOff_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('W_LMOff_InvCA_VNo|RET', 'OK');
        Start('W_LMOff_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_LMOff_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_LMOff_InvCA_VLM|INV', 'done');
        Observer.Expect('W_LMOff_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeOK')]
    procedure Plain_InvokeOK()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Plain";
        Pg2: Page "PGA BX W Plain";
    begin
        Start('W_Plain_InvOK0_SNo', 0, Row);
        Observer.Observe('W_Plain_InvOK0_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Plain_InvOK0_SNo|INV', 'done');
        Observer.Expect('W_Plain_InvOK0_SNo|RET', 'LookupOK');
        Start('W_Plain_InvOK0_VNo', 0, Row);
        Observer.Observe('W_Plain_InvOK0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_Plain_InvOK0_VNo|INV', 'done');
        Observer.Expect('W_Plain_InvOK0_VNo|RET', 'OK');
        Start('W_Plain_InvOK0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_Plain_InvOK0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_Plain_InvOK0_VLM|INV', 'done');
        Observer.Expect('W_Plain_InvOK0_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeCancel')]
    procedure Plain_InvokeCancel()
    var
        Row: Record "PGA BX W Row";
        Pg1: Page "PGA BX W Plain";
        Pg2: Page "PGA BX W Plain";
    begin
        Start('W_Plain_InvCA0_SNo', 0, Row);
        Observer.Observe('W_Plain_InvCA0_SNo|RET', Format(Page.RunModal(Page::"PGA BX W Plain")));
        Observer.Expect('W_Plain_InvCA0_SNo|INV', 'done');
        Observer.Expect('W_Plain_InvCA0_SNo|RET', 'LookupCancel');
        Start('W_Plain_InvCA0_VNo', 0, Row);
        Observer.Observe('W_Plain_InvCA0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('W_Plain_InvCA0_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('W_Plain_InvCA0_VNo|RET', 'OK');
        Start('W_Plain_InvCA0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('W_Plain_InvCA0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('W_Plain_InvCA0_VLM|INV', 'done');
        Observer.Expect('W_Plain_InvCA0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PGA BX W Plain")
    var
        Enabled: Boolean;
    begin
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_NoEdit(var P: TestPage "PGA BX W NoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_CurrNoEdit(var P: TestPage "PGA BX W CurrNoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig(var P: TestPage "PGA BX W LMTrig")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "PGA BX W Temp")
    var
        Enabled: Boolean;
    begin
        if TryOK_Temp(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Temp(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Ext(var P: TestPage "PGA BX W Ext")
    var
        Enabled: Boolean;
    begin
        if TryOK_Ext(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Ext(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_New(var P: TestPage "PGA BX W Plain")
    var
        Enabled: Boolean;
    begin
        P.New();
        P."Code".SetValue('Z');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff(var P: TestPage "PGA BX W LMOff")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_Filtered(var P: TestPage "PGA BX W Plain")
    var
        Enabled: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_TempE(var P: TestPage "PGA BX W TempE")
    var
        Enabled: Boolean;
    begin
        if TryOK_TempE(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_TempE(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeOK(var P: TestPage "PGA BX W LMTrig")
    begin
        if TryInvokeOK_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeCancel(var P: TestPage "PGA BX W LMTrig")
    begin
        if TryInvokeCancel_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeOK(var P: TestPage "PGA BX W LMOff")
    begin
        if TryInvokeOK_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeCancel(var P: TestPage "PGA BX W LMOff")
    begin
        if TryInvokeCancel_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeOK(var P: TestPage "PGA BX W Plain")
    begin
        if TryInvokeOK_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeCancel(var P: TestPage "PGA BX W Plain")
    begin
        if TryInvokeCancel_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryOK_Plain(var P: TestPage "PGA BX W Plain"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Plain(var P: TestPage "PGA BX W Plain"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_NoEdit(var P: TestPage "PGA BX W NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_NoEdit(var P: TestPage "PGA BX W NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_CurrNoEdit(var P: TestPage "PGA BX W CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_CurrNoEdit(var P: TestPage "PGA BX W CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMTrig(var P: TestPage "PGA BX W LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMTrig(var P: TestPage "PGA BX W LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Temp(var P: TestPage "PGA BX W Temp"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Temp(var P: TestPage "PGA BX W Temp"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Ext(var P: TestPage "PGA BX W Ext"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Ext(var P: TestPage "PGA BX W Ext"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMOff(var P: TestPage "PGA BX W LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMOff(var P: TestPage "PGA BX W LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_TempE(var P: TestPage "PGA BX W TempE"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_TempE(var P: TestPage "PGA BX W TempE"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMTrig(var P: TestPage "PGA BX W LMTrig")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMTrig(var P: TestPage "PGA BX W LMTrig")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMOff(var P: TestPage "PGA BX W LMOff")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMOff(var P: TestPage "PGA BX W LMOff")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_Plain(var P: TestPage "PGA BX W Plain")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_Plain(var P: TestPage "PGA BX W Plain")
    begin
        P.Cancel().Invoke();
    end;
}

codeunit 67030 "PGA BX N Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Cell: Text;

    local procedure Start(NewCell: Text; Rows: Integer; var Row: Record "PGA BX N Row")
    var
        I: Integer;
    begin
        Cell := NewCell;
        Row.Reset();
        Row.DeleteAll();
        for I := 1 to Rows do begin
            Row.Init();
            Row."Code" := 'R' + Format(100 + I);
            Row.Insert();
        end;
        Commit();
        Clear(Row);
        if Row.FindFirst() then;
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Plain()
    var
        Row: Record "PGA BX N Row";
        Pg6: Page "PGA BX N Plain";
        Pg7: Page "PGA BX N Plain";
        Pg8: Page "PGA BX N Plain";
        Pg9: Page "PGA BX N Plain";
        Pg13: Page "PGA BX N Plain";
        Pg14: Page "PGA BX N Plain";
        Pg15: Page "PGA BX N Plain";
        Pg18: Page "PGA BX N Plain";
        Pg20: Page "PGA BX N Plain";
        Pg21: Page "PGA BX N Plain";
    begin
        Start('N_Plain_SRec_Used', 2, Row);
        Observer.Observe('N_Plain_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX N Plain", Row)));
        Observer.Expect('N_Plain_SRec_Used|OK', 'true');
        Observer.Expect('N_Plain_SRec_Used|CA', 'true');
        Observer.Expect('N_Plain_SRec_Used|RET', 'LookupCancel');
        Start('N_Plain_SRec_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX N Plain", Row);
        Observer.Expect('N_Plain_SRec_Stmt|OK', 'true');
        Observer.Expect('N_Plain_SRec_Stmt|CA', 'ERR TestActionNotFound');
        Start('N_Plain_SNo_Used', 2, Row);
        Observer.Observe('N_Plain_SNo_Used|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Plain_SNo_Used|OK', 'true');
        Observer.Expect('N_Plain_SNo_Used|CA', 'true');
        Observer.Expect('N_Plain_SNo_Used|RET', 'LookupCancel');
        Start('N_Plain_SNo_Stmt', 2, Row);
        Page.RunModal(Page::"PGA BX N Plain");
        Observer.Expect('N_Plain_SNo_Stmt|OK', 'true');
        Observer.Expect('N_Plain_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('N_Plain_SId0_Used', 2, Row);
        Observer.Observe('N_Plain_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('N_Plain_SId0_Used|OK', 'true');
        Observer.Expect('N_Plain_SId0_Used|CA', 'true');
        Observer.Expect('N_Plain_SId0_Used|RET', 'LookupCancel');
        Start('N_Plain_SId0_Stmt', 2, Row);
        Page.RunModal(0, Row);
        Observer.Expect('N_Plain_SId0_Stmt|OK', 'true');
        Observer.Expect('N_Plain_SId0_Stmt|CA', 'ERR TestActionNotFound');
        Start('N_Plain_VNo_Used', 2, Row);
        Observer.Observe('N_Plain_VNo_Used|RET', Format(Pg6.RunModal()));
        Observer.Expect('N_Plain_VNo_Used|OK', 'true');
        Observer.Expect('N_Plain_VNo_Used|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Plain_VNo_Used|RET', 'OK');
        Start('N_Plain_VNo_Stmt', 2, Row);
        Pg7.RunModal();
        Observer.Expect('N_Plain_VNo_Stmt|OK', 'true');
        Observer.Expect('N_Plain_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('N_Plain_VLM_Used', 2, Row);
        Pg8.LookupMode(true);
        Observer.Observe('N_Plain_VLM_Used|RET', Format(Pg8.RunModal()));
        Observer.Expect('N_Plain_VLM_Used|OK', 'true');
        Observer.Expect('N_Plain_VLM_Used|CA', 'true');
        Observer.Expect('N_Plain_VLM_Used|RET', 'LookupCancel');
        Start('N_Plain_VLM_Stmt', 2, Row);
        Pg9.LookupMode(true);
        Pg9.RunModal();
        Observer.Expect('N_Plain_VLM_Stmt|OK', 'true');
        Observer.Expect('N_Plain_VLM_Stmt|CA', 'true');
        Start('N_Rows0_SNo', 0, Row);
        Observer.Observe('N_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_SNo|CA', 'true');
        Observer.Expect('N_Rows0_SNo|RET', 'LookupCancel');
        Start('N_Rows1_SNo', 1, Row);
        Observer.Observe('N_Rows1_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Rows1_SNo|OK', 'true');
        Observer.Expect('N_Rows1_SNo|CA', 'true');
        Observer.Expect('N_Rows1_SNo|RET', 'LookupCancel');
        Start('N_Rows50_SNo', 50, Row);
        Observer.Observe('N_Rows50_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Rows50_SNo|OK', 'true');
        Observer.Expect('N_Rows50_SNo|CA', 'true');
        Observer.Expect('N_Rows50_SNo|RET', 'LookupCancel');
        Start('N_Rows0_VNo', 0, Row);
        Observer.Observe('N_Rows0_VNo|RET', Format(Pg13.RunModal()));
        Observer.Expect('N_Rows0_VNo|OK', 'true');
        Observer.Expect('N_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_VNo|RET', 'OK');
        Start('N_Rows1_VNo', 1, Row);
        Observer.Observe('N_Rows1_VNo|RET', Format(Pg14.RunModal()));
        Observer.Expect('N_Rows1_VNo|OK', 'true');
        Observer.Expect('N_Rows1_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows1_VNo|RET', 'OK');
        Start('N_Rows50_VNo', 50, Row);
        Observer.Observe('N_Rows50_VNo|RET', Format(Pg15.RunModal()));
        Observer.Expect('N_Rows50_VNo|OK', 'true');
        Observer.Expect('N_Rows50_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows50_VNo|RET', 'OK');
        Start('N_Rows0_SRec_Used', 0, Row);
        Observer.Observe('N_Rows0_SRec_Used|RET', Format(Page.RunModal(Page::"PGA BX N Plain", Row)));
        Observer.Expect('N_Rows0_SRec_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_SRec_Used|CA', 'true');
        Observer.Expect('N_Rows0_SRec_Used|RET', 'LookupCancel');
        Start('N_Rows0_SId0_Used', 0, Row);
        Observer.Observe('N_Rows0_SId0_Used|RET', Format(Page.RunModal(0, Row)));
        Observer.Expect('N_Rows0_SId0_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_SId0_Used|CA', 'true');
        Observer.Expect('N_Rows0_SId0_Used|RET', 'LookupCancel');
        Start('N_Rows0_VLM_Used', 0, Row);
        Pg18.LookupMode(true);
        Observer.Observe('N_Rows0_VLM_Used|RET', Format(Pg18.RunModal()));
        Observer.Expect('N_Rows0_VLM_Used|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_VLM_Used|CA', 'true');
        Observer.Expect('N_Rows0_VLM_Used|RET', 'LookupCancel');
        Start('N_Rows0_SNo_Stmt', 0, Row);
        Page.RunModal(Page::"PGA BX N Plain");
        Observer.Expect('N_Rows0_SNo_Stmt|OK', 'true');
        Observer.Expect('N_Rows0_SNo_Stmt|CA', 'ERR TestActionNotFound');
        Start('N_Rows0_VLM_Stmt', 0, Row);
        Pg20.LookupMode(true);
        Pg20.RunModal();
        Observer.Expect('N_Rows0_VLM_Stmt|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Rows0_VLM_Stmt|CA', 'true');
        Start('N_Rows0_VNo_Stmt', 0, Row);
        Pg21.RunModal();
        Observer.Expect('N_Rows0_VNo_Stmt|OK', 'true');
        Observer.Expect('N_Rows0_VNo_Stmt|CA', 'ERR TestActionNotFound');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_NoEdit')]
    procedure NoEdit()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N NoEdit";
    begin
        Start('N_NoEdit_SNo', 2, Row);
        Observer.Observe('N_NoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX N NoEdit")));
        Observer.Expect('N_NoEdit_SNo|OK', 'true');
        Observer.Expect('N_NoEdit_SNo|CA', 'true');
        Observer.Expect('N_NoEdit_SNo|RET', 'LookupCancel');
        Start('N_NoEdit_VNo', 2, Row);
        Observer.Observe('N_NoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_NoEdit_VNo|OK', 'true');
        Observer.Expect('N_NoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_NoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_CurrNoEdit')]
    procedure CurrNoEdit()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N CurrNoEdit";
    begin
        Start('N_CurrNoEdit_SNo', 2, Row);
        Observer.Observe('N_CurrNoEdit_SNo|RET', Format(Page.RunModal(Page::"PGA BX N CurrNoEdit")));
        Observer.Expect('N_CurrNoEdit_SNo|OK', 'true');
        Observer.Expect('N_CurrNoEdit_SNo|CA', 'true');
        Observer.Expect('N_CurrNoEdit_SNo|RET', 'LookupCancel');
        Start('N_CurrNoEdit_VNo', 2, Row);
        Observer.Observe('N_CurrNoEdit_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_CurrNoEdit_VNo|OK', 'true');
        Observer.Expect('N_CurrNoEdit_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_CurrNoEdit_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig')]
    procedure LMTrig()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMTrig";
        Pg3: Page "PGA BX N LMTrig";
        Pg5: Page "PGA BX N LMTrig";
        Pg6: Page "PGA BX N LMTrig";
    begin
        Start('N_LMTrig_SNo', 2, Row);
        Observer.Observe('N_LMTrig_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMTrig")));
        Observer.Expect('N_LMTrig_SNo|OK', 'true');
        Observer.Expect('N_LMTrig_SNo|CA', 'true');
        Observer.Expect('N_LMTrig_SNo|RET', 'LookupCancel');
        Start('N_LMTrig_VNo', 2, Row);
        Observer.Observe('N_LMTrig_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMTrig_VNo|OK', 'true');
        Observer.Expect('N_LMTrig_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_LMTrig_VNo|RET', 'OK');
        Start('N_LMTrig_SStmt', 2, Row);
        Page.RunModal(Page::"PGA BX N LMTrig");
        Observer.Expect('N_LMTrig_SStmt|OK', 'true');
        Observer.Expect('N_LMTrig_SStmt|CA', 'ERR TestActionNotFound');
        Start('N_LMTrig_VLM', 2, Row);
        Pg3.LookupMode(true);
        Observer.Observe('N_LMTrig_VLM|RET', Format(Pg3.RunModal()));
        Observer.Expect('N_LMTrig_VLM|OK', 'true');
        Observer.Expect('N_LMTrig_VLM|CA', 'true');
        Observer.Expect('N_LMTrig_VLM|RET', 'LookupCancel');
        Start('N_LMTrig_Rows0_SNo', 0, Row);
        Observer.Observe('N_LMTrig_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMTrig")));
        Observer.Expect('N_LMTrig_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_LMTrig_Rows0_SNo|CA', 'true');
        Observer.Expect('N_LMTrig_Rows0_SNo|RET', 'LookupCancel');
        Start('N_LMTrig_Rows0_VNo', 0, Row);
        Observer.Observe('N_LMTrig_Rows0_VNo|RET', Format(Pg5.RunModal()));
        Observer.Expect('N_LMTrig_Rows0_VNo|OK', 'true');
        Observer.Expect('N_LMTrig_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_LMTrig_Rows0_VNo|RET', 'OK');
        Start('N_LMTrig_Rows0_VLM', 0, Row);
        Pg6.LookupMode(true);
        Observer.Observe('N_LMTrig_Rows0_VLM|RET', Format(Pg6.RunModal()));
        Observer.Expect('N_LMTrig_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_LMTrig_Rows0_VLM|CA', 'true');
        Observer.Expect('N_LMTrig_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Temp')]
    procedure Temp()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Temp";
    begin
        Start('N_Temp_SNo', 2, Row);
        Observer.Observe('N_Temp_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Temp")));
        Observer.Expect('N_Temp_SNo|OK', 'true');
        Observer.Expect('N_Temp_SNo|CA', 'true');
        Observer.Expect('N_Temp_SNo|RET', 'LookupCancel');
        Start('N_Temp_VNo', 2, Row);
        Observer.Observe('N_Temp_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_Temp_VNo|OK', 'true');
        Observer.Expect('N_Temp_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Temp_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Ext')]
    procedure Ext()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Ext";
    begin
        Start('N_Ext_SNo', 2, Row);
        Observer.Observe('N_Ext_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Ext")));
        Observer.Expect('N_Ext_SNo|OK', 'true');
        Observer.Expect('N_Ext_SNo|CA', 'true');
        Observer.Expect('N_Ext_SNo|RET', 'LookupCancel');
        Start('N_Ext_VNo', 2, Row);
        Observer.Observe('N_Ext_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_Ext_VNo|OK', 'true');
        Observer.Expect('N_Ext_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Ext_VNo|RET', 'OK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_New')]
    procedure Plain_New()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Plain";
        Pg3: Page "PGA BX N Plain";
        Pg4: Page "PGA BX N Plain";
    begin
        Start('N_NewRec_SNo', 2, Row);
        Observer.Observe('N_NewRec_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_NewRec_SNo|OK', 'true');
        Observer.Expect('N_NewRec_SNo|CA', 'true');
        Observer.Expect('N_NewRec_SNo|RET', 'LookupCancel');
        Start('N_NewRec_VNo', 2, Row);
        Observer.Observe('N_NewRec_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_NewRec_VNo|OK', 'true');
        Observer.Expect('N_NewRec_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_NewRec_VNo|RET', 'OK');
        Start('N_NewRecEmpty_SNo', 0, Row);
        Observer.Observe('N_NewRecEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_NewRecEmpty_SNo|OK', 'true');
        Observer.Expect('N_NewRecEmpty_SNo|CA', 'true');
        Observer.Expect('N_NewRecEmpty_SNo|RET', 'LookupCancel');
        Start('N_NewRecEmpty_VNo', 0, Row);
        Observer.Observe('N_NewRecEmpty_VNo|RET', Format(Pg3.RunModal()));
        Observer.Expect('N_NewRecEmpty_VNo|OK', 'true');
        Observer.Expect('N_NewRecEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_NewRecEmpty_VNo|RET', 'OK');
        Start('N_NewRecEmpty_VLM', 0, Row);
        Pg4.LookupMode(true);
        Observer.Observe('N_NewRecEmpty_VLM|RET', Format(Pg4.RunModal()));
        Observer.Expect('N_NewRecEmpty_VLM|OK', 'true');
        Observer.Expect('N_NewRecEmpty_VLM|CA', 'true');
        Observer.Expect('N_NewRecEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff')]
    procedure LMOff()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMOff";
        Pg2: Page "PGA BX N LMOff";
        Pg4: Page "PGA BX N LMOff";
        Pg5: Page "PGA BX N LMOff";
    begin
        Start('N_LMOff_SNo', 2, Row);
        Observer.Observe('N_LMOff_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMOff")));
        Observer.Expect('N_LMOff_SNo|OK', 'true');
        Observer.Expect('N_LMOff_SNo|CA', 'true');
        Observer.Expect('N_LMOff_SNo|RET', 'LookupCancel');
        Start('N_LMOff_VNo', 2, Row);
        Observer.Observe('N_LMOff_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMOff_VNo|OK', 'true');
        Observer.Expect('N_LMOff_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_LMOff_VNo|RET', 'OK');
        Start('N_LMOff_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_LMOff_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_LMOff_VLM|OK', 'true');
        Observer.Expect('N_LMOff_VLM|CA', 'true');
        Observer.Expect('N_LMOff_VLM|RET', 'LookupCancel');
        Start('N_LMOff_Rows0_SNo', 0, Row);
        Observer.Observe('N_LMOff_Rows0_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMOff")));
        Observer.Expect('N_LMOff_Rows0_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_LMOff_Rows0_SNo|CA', 'true');
        Observer.Expect('N_LMOff_Rows0_SNo|RET', 'LookupCancel');
        Start('N_LMOff_Rows0_VNo', 0, Row);
        Observer.Observe('N_LMOff_Rows0_VNo|RET', Format(Pg4.RunModal()));
        Observer.Expect('N_LMOff_Rows0_VNo|OK', 'true');
        Observer.Expect('N_LMOff_Rows0_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_LMOff_Rows0_VNo|RET', 'OK');
        Start('N_LMOff_Rows0_VLM', 0, Row);
        Pg5.LookupMode(true);
        Observer.Observe('N_LMOff_Rows0_VLM|RET', Format(Pg5.RunModal()));
        Observer.Expect('N_LMOff_Rows0_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_LMOff_Rows0_VLM|CA', 'true');
        Observer.Expect('N_LMOff_Rows0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_Filtered')]
    procedure Plain_Filtered()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Plain";
        Pg2: Page "PGA BX N Plain";
    begin
        Start('N_Filtered_SNo', 2, Row);
        Observer.Observe('N_Filtered_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Filtered_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Filtered_SNo|CA', 'true');
        Observer.Expect('N_Filtered_SNo|RET', 'LookupCancel');
        Start('N_Filtered_VNo', 2, Row);
        Observer.Observe('N_Filtered_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_Filtered_VNo|OK', 'true');
        Observer.Expect('N_Filtered_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_Filtered_VNo|RET', 'OK');
        Start('N_Filtered_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_Filtered_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_Filtered_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_Filtered_VLM|CA', 'true');
        Observer.Expect('N_Filtered_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_TempE')]
    procedure TempE()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N TempE";
        Pg2: Page "PGA BX N TempE";
    begin
        Start('N_TempEmpty_SNo', 2, Row);
        Observer.Observe('N_TempEmpty_SNo|RET', Format(Page.RunModal(Page::"PGA BX N TempE")));
        Observer.Expect('N_TempEmpty_SNo|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_TempEmpty_SNo|CA', 'true');
        Observer.Expect('N_TempEmpty_SNo|RET', 'LookupCancel');
        Start('N_TempEmpty_VNo', 2, Row);
        Observer.Observe('N_TempEmpty_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_TempEmpty_VNo|OK', 'true');
        Observer.Expect('N_TempEmpty_VNo|CA', 'ERR TestActionNotFound');
        Observer.Expect('N_TempEmpty_VNo|RET', 'OK');
        Start('N_TempEmpty_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_TempEmpty_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_TempEmpty_VLM|OK', 'ERR TestActionNotFound');
        Observer.Expect('N_TempEmpty_VLM|CA', 'true');
        Observer.Expect('N_TempEmpty_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeOK')]
    procedure LMTrig_InvokeOK()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMTrig";
        Pg2: Page "PGA BX N LMTrig";
    begin
        Start('N_LMTrig_InvOK_SNo', 2, Row);
        Observer.Observe('N_LMTrig_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMTrig")));
        Observer.Expect('N_LMTrig_InvOK_SNo|INV', 'done');
        Observer.Expect('N_LMTrig_InvOK_SNo|RET', 'LookupOK');
        Start('N_LMTrig_InvOK_VNo', 2, Row);
        Observer.Observe('N_LMTrig_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMTrig_InvOK_VNo|INV', 'done');
        Observer.Expect('N_LMTrig_InvOK_VNo|RET', 'OK');
        Start('N_LMTrig_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_LMTrig_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_LMTrig_InvOK_VLM|INV', 'done');
        Observer.Expect('N_LMTrig_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMTrig_InvokeCancel')]
    procedure LMTrig_InvokeCancel()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMTrig";
        Pg2: Page "PGA BX N LMTrig";
    begin
        Start('N_LMTrig_InvCA_SNo', 2, Row);
        Observer.Observe('N_LMTrig_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMTrig")));
        Observer.Expect('N_LMTrig_InvCA_SNo|INV', 'done');
        Observer.Expect('N_LMTrig_InvCA_SNo|RET', 'LookupCancel');
        Start('N_LMTrig_InvCA_VNo', 2, Row);
        Observer.Observe('N_LMTrig_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMTrig_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('N_LMTrig_InvCA_VNo|RET', 'OK');
        Start('N_LMTrig_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_LMTrig_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_LMTrig_InvCA_VLM|INV', 'done');
        Observer.Expect('N_LMTrig_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeOK')]
    procedure LMOff_InvokeOK()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMOff";
        Pg2: Page "PGA BX N LMOff";
    begin
        Start('N_LMOff_InvOK_SNo', 2, Row);
        Observer.Observe('N_LMOff_InvOK_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMOff")));
        Observer.Expect('N_LMOff_InvOK_SNo|INV', 'done');
        Observer.Expect('N_LMOff_InvOK_SNo|RET', 'LookupOK');
        Start('N_LMOff_InvOK_VNo', 2, Row);
        Observer.Observe('N_LMOff_InvOK_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMOff_InvOK_VNo|INV', 'done');
        Observer.Expect('N_LMOff_InvOK_VNo|RET', 'OK');
        Start('N_LMOff_InvOK_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_LMOff_InvOK_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_LMOff_InvOK_VLM|INV', 'done');
        Observer.Expect('N_LMOff_InvOK_VLM|RET', 'LookupOK');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_LMOff_InvokeCancel')]
    procedure LMOff_InvokeCancel()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N LMOff";
        Pg2: Page "PGA BX N LMOff";
    begin
        Start('N_LMOff_InvCA_SNo', 2, Row);
        Observer.Observe('N_LMOff_InvCA_SNo|RET', Format(Page.RunModal(Page::"PGA BX N LMOff")));
        Observer.Expect('N_LMOff_InvCA_SNo|INV', 'done');
        Observer.Expect('N_LMOff_InvCA_SNo|RET', 'LookupCancel');
        Start('N_LMOff_InvCA_VNo', 2, Row);
        Observer.Observe('N_LMOff_InvCA_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_LMOff_InvCA_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('N_LMOff_InvCA_VNo|RET', 'OK');
        Start('N_LMOff_InvCA_VLM', 2, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_LMOff_InvCA_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_LMOff_InvCA_VLM|INV', 'done');
        Observer.Expect('N_LMOff_InvCA_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeOK')]
    procedure Plain_InvokeOK()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Plain";
        Pg2: Page "PGA BX N Plain";
    begin
        Start('N_Plain_InvOK0_SNo', 0, Row);
        Observer.Observe('N_Plain_InvOK0_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Plain_InvOK0_SNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('N_Plain_InvOK0_SNo|RET', 'LookupCancel');
        Start('N_Plain_InvOK0_VNo', 0, Row);
        Observer.Observe('N_Plain_InvOK0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_Plain_InvOK0_VNo|INV', 'done');
        Observer.Expect('N_Plain_InvOK0_VNo|RET', 'OK');
        Start('N_Plain_InvOK0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_Plain_InvOK0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_Plain_InvOK0_VLM|INV', 'ERR TestActionNotFound');
        Observer.Expect('N_Plain_InvOK0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('H_Plain_InvokeCancel')]
    procedure Plain_InvokeCancel()
    var
        Row: Record "PGA BX N Row";
        Pg1: Page "PGA BX N Plain";
        Pg2: Page "PGA BX N Plain";
    begin
        Start('N_Plain_InvCA0_SNo', 0, Row);
        Observer.Observe('N_Plain_InvCA0_SNo|RET', Format(Page.RunModal(Page::"PGA BX N Plain")));
        Observer.Expect('N_Plain_InvCA0_SNo|INV', 'done');
        Observer.Expect('N_Plain_InvCA0_SNo|RET', 'LookupCancel');
        Start('N_Plain_InvCA0_VNo', 0, Row);
        Observer.Observe('N_Plain_InvCA0_VNo|RET', Format(Pg1.RunModal()));
        Observer.Expect('N_Plain_InvCA0_VNo|INV', 'ERR TestActionNotFound');
        Observer.Expect('N_Plain_InvCA0_VNo|RET', 'OK');
        Start('N_Plain_InvCA0_VLM', 0, Row);
        Pg2.LookupMode(true);
        Observer.Observe('N_Plain_InvCA0_VLM|RET', Format(Pg2.RunModal()));
        Observer.Expect('N_Plain_InvCA0_VLM|INV', 'done');
        Observer.Expect('N_Plain_InvCA0_VLM|RET', 'LookupCancel');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure H_Plain(var P: TestPage "PGA BX N Plain")
    var
        Enabled: Boolean;
    begin
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_NoEdit(var P: TestPage "PGA BX N NoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_NoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_CurrNoEdit(var P: TestPage "PGA BX N CurrNoEdit")
    var
        Enabled: Boolean;
    begin
        if TryOK_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_CurrNoEdit(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig(var P: TestPage "PGA BX N LMTrig")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMTrig(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Temp(var P: TestPage "PGA BX N Temp")
    var
        Enabled: Boolean;
    begin
        if TryOK_Temp(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Temp(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Ext(var P: TestPage "PGA BX N Ext")
    var
        Enabled: Boolean;
    begin
        if TryOK_Ext(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Ext(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_New(var P: TestPage "PGA BX N Plain")
    var
        Enabled: Boolean;
    begin
        P.New();
        P."Code".SetValue('Z');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff(var P: TestPage "PGA BX N LMOff")
    var
        Enabled: Boolean;
    begin
        if TryOK_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_LMOff(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_Filtered(var P: TestPage "PGA BX N Plain")
    var
        Enabled: Boolean;
    begin
        P.Filter.SetFilter("Code", 'NOPE');
        if TryOK_Plain(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_Plain(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_TempE(var P: TestPage "PGA BX N TempE")
    var
        Enabled: Boolean;
    begin
        if TryOK_TempE(P, Enabled) then
            Observer.Observe(Cell + '|OK', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|OK', 'ERR ' + GetLastErrorCode());
        if TryCancel_TempE(P, Enabled) then
            Observer.Observe(Cell + '|CA', Format(Enabled, 0, 9))
        else
            Observer.Observe(Cell + '|CA', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeOK(var P: TestPage "PGA BX N LMTrig")
    begin
        if TryInvokeOK_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMTrig_InvokeCancel(var P: TestPage "PGA BX N LMTrig")
    begin
        if TryInvokeCancel_LMTrig(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeOK(var P: TestPage "PGA BX N LMOff")
    begin
        if TryInvokeOK_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_LMOff_InvokeCancel(var P: TestPage "PGA BX N LMOff")
    begin
        if TryInvokeCancel_LMOff(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeOK(var P: TestPage "PGA BX N Plain")
    begin
        if TryInvokeOK_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [ModalPageHandler]
    procedure H_Plain_InvokeCancel(var P: TestPage "PGA BX N Plain")
    begin
        if TryInvokeCancel_Plain(P) then
            Observer.Observe(Cell + '|INV', 'done')
        else
            Observer.Observe(Cell + '|INV', 'ERR ' + GetLastErrorCode());
    end;

    [TryFunction]
    local procedure TryOK_Plain(var P: TestPage "PGA BX N Plain"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Plain(var P: TestPage "PGA BX N Plain"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_NoEdit(var P: TestPage "PGA BX N NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_NoEdit(var P: TestPage "PGA BX N NoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_CurrNoEdit(var P: TestPage "PGA BX N CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_CurrNoEdit(var P: TestPage "PGA BX N CurrNoEdit"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMTrig(var P: TestPage "PGA BX N LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMTrig(var P: TestPage "PGA BX N LMTrig"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Temp(var P: TestPage "PGA BX N Temp"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Temp(var P: TestPage "PGA BX N Temp"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_Ext(var P: TestPage "PGA BX N Ext"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_Ext(var P: TestPage "PGA BX N Ext"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_LMOff(var P: TestPage "PGA BX N LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_LMOff(var P: TestPage "PGA BX N LMOff"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryOK_TempE(var P: TestPage "PGA BX N TempE"; var Enabled: Boolean)
    begin
        Enabled := P.OK().Enabled();
    end;

    [TryFunction]
    local procedure TryCancel_TempE(var P: TestPage "PGA BX N TempE"; var Enabled: Boolean)
    begin
        Enabled := P.Cancel().Enabled();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMTrig(var P: TestPage "PGA BX N LMTrig")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMTrig(var P: TestPage "PGA BX N LMTrig")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_LMOff(var P: TestPage "PGA BX N LMOff")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_LMOff(var P: TestPage "PGA BX N LMOff")
    begin
        P.Cancel().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeOK_Plain(var P: TestPage "PGA BX N Plain")
    begin
        P.OK().Invoke();
    end;

    [TryFunction]
    local procedure TryInvokeCancel_Plain(var P: TestPage "PGA BX N Plain")
    begin
        P.Cancel().Invoke();
    end;
}
