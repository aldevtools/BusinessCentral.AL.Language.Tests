// Issue 6924 (al-runtime-rs): what a Page variable holds after its RunModal ended in an error, on the page types that
// modal-close cases did not cover yet.
// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-runmodal-method
// Scope: in-scope (Cloud-compatible)
// Fixtures used: none (declares the objects of MxModalCloseClearedTypesTests.al)
// BC versions: 27.5+
// local object: the claims need one page of each page type, each with a global the test can set and read, plus its source
// table and the control add-in a UserControlHost page must hold.
table 55500 "MX Cl Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

controladdin "MX Cl AddIn"
{
}

page 55500 "MX Cl CardPart"
{
    PageType = CardPart;
    Caption = 'MX Cl CardPart';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55502 "MX Cl ListPart"
{
    PageType = ListPart;
    Caption = 'MX Cl ListPart';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55504 "MX Cl HeadlinePart"
{
    PageType = HeadlinePart;
    Caption = 'MX Cl HeadlinePart';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55506 "MX Cl API"
{
    PageType = API;
    Caption = 'MX Cl API';
    SourceTable = "MX Cl Row";
    APIPublisher = 'alruntime';
    APIGroup = 'probe';
    APIVersion = 'v1.0';
    EntityName = 'clRow';
    EntitySetName = 'clRows';
    DelayedInsert = true;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55508 "MX Cl ConfigurationDialog"
{
    PageType = ConfigurationDialog;
    Caption = 'MX Cl ConfigurationDialog';
    SourceTable = "MX Cl Row";
    Extensible = false;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55510 "MX Cl PromptDialog"
{
    PageType = PromptDialog;
    Caption = 'MX Cl PromptDialog';
    SourceTable = "MX Cl Row";
    Extensible = false;
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55512 "MX Cl UserControlHost"
{
    PageType = UserControlHost;
    Caption = 'MX Cl UserControlHost';

    layout
    {
        area(Content)
        {
            usercontrol(Ctl; "MX Cl AddIn") { ApplicationArea = All; }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55514 "MX Cl RoleCenter"
{
    PageType = RoleCenter;
    Caption = 'MX Cl RoleCenter';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55516 "MX Cl ReportPreview"
{
    PageType = ReportPreview;
    Caption = 'MX Cl ReportPreview';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55518 "MX Cl ReportProcessingOnly"
{
    PageType = ReportProcessingOnly;
    Caption = 'MX Cl ReportProcessingOnly';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}

page 55520 "MX Cl XmlPort"
{
    PageType = XmlPort;
    Caption = 'MX Cl XmlPort';
    SourceTable = "MX Cl Row";

    layout
    {
        area(Content)
        {
            group(Grp)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
            }
        }
    }

    var
        G: Integer;

    procedure SetG(Value: Integer)
    begin
        G := Value;
    end;

    procedure GetG(): Integer
    begin
        exit(G);
    end;
}
