// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The table and pages of the Lnk_* cells of NoSrcPartOwnUpdate.al (al-runner issue 10372): a Document host with one linked subform
// and one linked list factbox over a link table, each SubPageLink differing per host page. Each linked part has exactly one row on
// each of the two host rows.

// local object: the rows of the linked parts, one per distinct linked value.
table 65320 "TP NSU Link Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Line No."; Integer) { }
        field(2; "Boolean Field"; Boolean) { }
        field(3; "Integer Field"; Integer) { }
        field(4; "Code Field"; Code[20]) { }
        field(5; "Name Field"; Text[50]) { }
        field(6; "Option Field"; Option) { OptionMembers = " ",Draft,Active,Closed; }
        field(7; Message; Text[100]) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

// local object: the linked subform, with a logged OnAfterGetRecord.
page 65321 "TP NSU Link Lines"
{
    PageType = ListPart;
    SourceTable = "TP NSU Link Row";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LinkMessage; Rec.Message) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('LinkedAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: the linked list factbox, with a logged OnAfterGetCurrRecord.
page 65322 "TP NSU Link Box"
{
    PageType = ListPart;
    SourceTable = "TP NSU Link Row";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LinkMessage; Rec.Message) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('BoxAGCR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Boolean entry whose value differs.
page 65323 "TP NSU Lnk BoolD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = field("Boolean Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Boolean Field" = field("Boolean Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk BoolD.
pageextension 65334 "TP NSU Lnk BoolD Ext" extends "TP NSU Lnk BoolD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Integer entry with the same value.
page 65324 "TP NSU Lnk IntS"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk IntS.
pageextension 65335 "TP NSU Lnk IntS Ext" extends "TP NSU Lnk IntS"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Code entry with the same value.
page 65325 "TP NSU Lnk CodeS"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk CodeS.
pageextension 65336 "TP NSU Lnk CodeS Ext" extends "TP NSU Lnk CodeS"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Text entry with the same value.
page 65326 "TP NSU Lnk TextS"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Name Field" = field("Name Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Name Field" = field("Name Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk TextS.
pageextension 65337 "TP NSU Lnk TextS Ext" extends "TP NSU Lnk TextS"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Option entry with the same value.
page 65327 "TP NSU Lnk OptS"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Option Field" = field("Option Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Option Field" = field("Option Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk OptS.
pageextension 65338 "TP NSU Lnk OptS Ext" extends "TP NSU Lnk OptS"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Code entry whose value differs.
page 65328 "TP NSU Lnk CodeD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk CodeD.
pageextension 65339 "TP NSU Lnk CodeD Ext" extends "TP NSU Lnk CodeD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Text entry whose value differs.
page 65329 "TP NSU Lnk TextD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Name Field" = field("Name Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Name Field" = field("Name Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk TextD.
pageextension 65340 "TP NSU Lnk TextD Ext" extends "TP NSU Lnk TextD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on one Option entry whose value differs.
page 65330 "TP NSU Lnk OptD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Option Field" = field("Option Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Option Field" = field("Option Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk OptD.
pageextension 65341 "TP NSU Lnk OptD Ext" extends "TP NSU Lnk OptD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on an Integer entry with the same value and a Text entry that differs.
page 65331 "TP NSU Lnk IntSTextD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk IntSTextD.
pageextension 65342 "TP NSU Lnk IntSTextD Ext" extends "TP NSU Lnk IntSTextD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on an Integer entry that differs and a Text entry with the same value.
page 65332 "TP NSU Lnk IntDTextS"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk IntDTextS.
pageextension 65343 "TP NSU Lnk IntDTextS Ext" extends "TP NSU Lnk IntDTextS"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host whose two parts link on Integer, Text and Boolean entries that all differ.
page 65333 "TP NSU Lnk ThreeD"
{
    PageType = Document;
    SourceTable = "ALT Universal";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(RowNo; Rec."Entry No.") { ApplicationArea = All; }
            }
            part(Lines; "TP NSU Link Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field"), "Boolean Field" = field("Boolean Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Integer Field"), "Name Field" = field("Name Field"), "Boolean Field" = field("Boolean Field");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('HostAGR');
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk ThreeD.
pageextension 65344 "TP NSU Lnk ThreeD Ext" extends "TP NSU Lnk ThreeD"
{
    actions
    {
        addlast(Processing)
        {
            action(LnkAction)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    ExtLog.Add('Action');
                end;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('ExtAGCR');
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}
