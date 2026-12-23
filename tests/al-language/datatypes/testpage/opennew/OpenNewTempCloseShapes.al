// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-api-pagetype
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); this file defines the tables, pages and codeunits (objects 57920..57975)
// local object: the key type, where the row comes from, whether the key is on the page and the page triggers are what the tests vary
// Probe (runner pull request 10794, page shapes it left unmeasured): TestPage OpenNew of a page over a temporary source table,
//   then a SetValue of the Label field and Close. The row comes from OnOpenPage (Rec.Init and Insert with a blank key, or with a
//   key that is not blank) or from OnNewRecord (Rec.Id set, or left blank). Key types Integer, Code and Guid. Card pages with the key
//   field on the page and without it, each with and without OnInsertRecord, OnModifyRecord, OnQueryClosePage and OnClosePage
//   triggers that write a letter to a SingleInstance log; List and Document pages for the Integer key.
// Readings: the key on the page after OpenNew, whether SetValue and Close raised (text and code), the triggers that ran after
//   OpenNew, after SetValue and after Close.
// BC versions: 27, 28, 29
table 57920 "PSP ON Int Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Label; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

table 57921 "PSP ON Code Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10]) { }
        field(2; Label; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

table 57922 "PSP ON Guid Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Guid) { }
        field(2; Label; Text[30]) { }
    }

    keys
    {
        key(PK; Id) { }
    }
}

codeunit 57923 "PSP ON Log"
{
    SingleInstance = true;

    var
        Text: Text;

    procedure Add(Entry: Text)
    begin
        Text += Entry;
    end;

    procedure Take() Result: Text
    begin
        Result := Text;
        Text := '';
    end;
}

page 57924 "PSP ON IntCardOpen"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57925 "PSP ON IntCardOpenBlank"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57926 "PSP ON IntCardNew"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57927 "PSP ON CodeCardOpen"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 'K1';
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57928 "PSP ON CodeCardOpenBlank"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57929 "PSP ON CodeCardNew"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 'K1';
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57930 "PSP ON GuidCardOpen"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := CreateGuid();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57931 "PSP ON GuidCardOpenBlank"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57932 "PSP ON GuidCardNew"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := CreateGuid();
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57933 "PSP ON IntCardOpenNT"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57934 "PSP ON IntCardOpenBlankNT"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57935 "PSP ON IntCardNewNT"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;
}

page 57936 "PSP ON CodeCardOpenNT"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 'K1';
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57937 "PSP ON CodeCardOpenBlankNT"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57938 "PSP ON CodeCardNewNT"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 'K1';
        Log.Add('N;');
    end;
}

page 57939 "PSP ON GuidCardOpenNT"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := CreateGuid();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57940 "PSP ON GuidCardOpenBlankNT"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57941 "PSP ON GuidCardNewNT"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := CreateGuid();
        Log.Add('N;');
    end;
}

page 57942 "PSP ON IntListOpen"
{
    PageType = List;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57943 "PSP ON IntListNew"
{
    PageType = List;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57944 "PSP ON IntDocumentOpen"
{
    PageType = Document;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57945 "PSP ON IntDocumentNew"
{
    PageType = Document;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
            }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57946 "PSP ON IntCardNewBlank"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Id; Rec.Id) { ApplicationArea = All; }
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57947 "PSP ON IntCardOpenNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57948 "PSP ON IntCardOpenBlankNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57949 "PSP ON IntCardNewNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57950 "PSP ON CodeCardOpenNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 'K1';
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57951 "PSP ON CodeCardOpenBlankNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57952 "PSP ON CodeCardNewNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 'K1';
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57953 "PSP ON GuidCardOpenNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := CreateGuid();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57954 "PSP ON GuidCardOpenBlankNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57955 "PSP ON GuidCardNewNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := CreateGuid();
        Log.Add('N;');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I;');
        exit(true);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M;');
        exit(true);
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    begin
        Log.Add('Q;');
        exit(true);
    end;

    trigger OnClosePage()
    begin
        Log.Add('C;');
    end;
}

page 57956 "PSP ON IntCardOpenNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 5;
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57957 "PSP ON IntCardOpenBlankNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57958 "PSP ON IntCardNewNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Int Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 5;
        Log.Add('N;');
    end;
}

page 57959 "PSP ON CodeCardOpenNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := 'K1';
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57960 "PSP ON CodeCardOpenBlankNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57961 "PSP ON CodeCardNewNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Code Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := 'K1';
        Log.Add('N;');
    end;
}

page 57962 "PSP ON GuidCardOpenNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Id := CreateGuid();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57963 "PSP ON GuidCardOpenBlankNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnOpenPage()
    begin
        Rec.Init();
        Rec.Insert();
        Log.Add('O;');
    end;
}

page 57964 "PSP ON GuidCardNewNTNK"
{
    PageType = Card;
    SourceTable = "PSP ON Guid Row";
    SourceTableTemporary = true;
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
                field(Label; Rec.Label) { ApplicationArea = All; }
        }
    }

    var
        Log: Codeunit "PSP ON Log";

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Rec.Id := CreateGuid();
        Log.Add('N;');
    end;
}

codeunit 57975 "PSP ON Close Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "PSP ON Log";

    [Test]
    procedure IntCardOpen_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpen";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenBlank_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenBlank";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Int Row already exists. Identification fields and values: Id=''0''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardNew_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardNew";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '5');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpen_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpen";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenBlank_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenBlank";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Code Row already exists. Identification fields and values: Id=''''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardNew_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardNew";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', 'K1');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpen_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpen";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'Yes');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenBlank_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenBlank";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'Yes');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Guid Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardNew_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardNew";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'No');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenBlankPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenBlankNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Int Row already exists. Identification fields and values: Id=''0''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardNewPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardNewNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '5');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenBlankPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenBlankNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Code Row already exists. Identification fields and values: Id=''''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardNewPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardNewNT";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', 'K1');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenNT";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'Yes');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenBlankPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenBlankNT";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'Yes');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'Validation error for Field: ,  Message = ''The record in table PSP ON Guid Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''''');
        Observer.Expect('set|code', 'TestValidation');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardNewPlain_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardNewNT";
        G: Guid;
    begin
        Log.Take();
        P.OpenNew();
        Evaluate(G, P.Id.Value());
        Observer.Observe('idBlank', Format(IsNullGuid(G)));
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('idBlank', 'No');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntListOpen_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntListOpen";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntListNew_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntListNew";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '5');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntDocumentOpen_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntDocumentOpen";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntDocumentNew_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntDocumentNew";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '5');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardNewBlank_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardNewBlank";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('id', P.Id.Value());
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('id', '0');
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', 'I;');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'M;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenBlankNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenBlankNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Int Row already exists. Identification fields and values: Id=''0''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', 'I;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardNewNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardNewNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenBlankNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenBlankNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Code Row already exists. Identification fields and values: Id=''''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', 'I;');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardNewNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardNewNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenBlankNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenBlankNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Guid Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', 'I;');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardNewNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardNewNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', 'I;Q;C;');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardOpenBlankPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardOpenBlankNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Int Row already exists. Identification fields and values: Id=''0''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure IntCardNewPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON IntCardNewNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardOpenBlankPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardOpenBlankNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Code Row already exists. Identification fields and values: Id=''''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure CodeCardNewPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON CodeCardNewNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardOpenBlankPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardOpenBlankNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'O;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'The record in table PSP ON Guid Row already exists. Identification fields and values: Id=''{00000000-0000-0000-0000-000000000000}''');
        Observer.Expect('close|code', 'TestWrapped');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;

    [Test]
    procedure GuidCardNewPlainNoKey_OpenNew_SetValueClose()
    var
        Observer: Codeunit "Probe Observer";
        P: TestPage "PSP ON GuidCardNewNTNK";
    begin
        Log.Take();
        P.OpenNew();
        Observer.Observe('logOpen', Log.Take());
        asserterror begin
            P.Label.SetValue('x');
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('set');
        Observer.Observe('logSet', Log.Take());
        asserterror begin
            P.Close();
            Error('PSP_NO_ERROR');
        end;
        Observer.ObserveError('close');
        Observer.Observe('logClose', Log.Take());
        Observer.Expect('logOpen', 'N;');
        Observer.Expect('set|text', 'PSP_NO_ERROR');
        Observer.Expect('set|code', 'Dialog');
        Observer.Expect('logSet', '');
        Observer.Expect('close|text', 'PSP_NO_ERROR');
        Observer.Expect('close|code', 'Dialog');
        Observer.Expect('logClose', '');
        Observer.Verify();
    end;
}
