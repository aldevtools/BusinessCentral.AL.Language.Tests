// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000)
//
// The table and pages of the Lnk_* cells of NoSrcPartOwnUpdate.al (al-runner issue 10372): a Document host with one linked subform
// and one linked list factbox over a link table, each SubPageLink differing per host page. In the first Lnk_* cells each linked part has
// exactly one row on each of the two host rows; the walk cells use more host rows and part rows.

// local object: the rows of the linked parts, the linked values and, in the walk cells, several rows of one value.
table 69231 "TP NSU Link Row"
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
        field(8; "Status Field"; Enum "ALT Status") { }
        field(9; "Date Field"; Date) { }
        field(10; "Guid Field"; Guid) { }
        field(11; "Decimal Field"; Decimal) { }
        field(12; "BigInteger Field"; BigInteger) { }
    }

    keys
    {
        key(PK; "Line No.") { Clustered = true; }
    }
}

// local object: the linked subform, with a logged OnAfterGetRecord.
page 69231 "TP NSU Link Lines"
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
page 69232 "TP NSU Link Box"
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
page 69233 "TP NSU Lnk BoolD"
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
pageextension 69234 "TP NSU Lnk BoolD Ext" extends "TP NSU Lnk BoolD"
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
page 69234 "TP NSU Lnk IntS"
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
pageextension 69235 "TP NSU Lnk IntS Ext" extends "TP NSU Lnk IntS"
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
page 69235 "TP NSU Lnk CodeS"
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
pageextension 69236 "TP NSU Lnk CodeS Ext" extends "TP NSU Lnk CodeS"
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
page 69236 "TP NSU Lnk TextS"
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
pageextension 69237 "TP NSU Lnk TextS Ext" extends "TP NSU Lnk TextS"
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
page 69237 "TP NSU Lnk OptS"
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
pageextension 69238 "TP NSU Lnk OptS Ext" extends "TP NSU Lnk OptS"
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
page 69238 "TP NSU Lnk CodeD"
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
pageextension 69239 "TP NSU Lnk CodeD Ext" extends "TP NSU Lnk CodeD"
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
page 69239 "TP NSU Lnk TextD"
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
pageextension 69240 "TP NSU Lnk TextD Ext" extends "TP NSU Lnk TextD"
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
page 69240 "TP NSU Lnk OptD"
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
pageextension 69241 "TP NSU Lnk OptD Ext" extends "TP NSU Lnk OptD"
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
page 69241 "TP NSU Lnk IntSTextD"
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
pageextension 69242 "TP NSU Lnk IntSTextD Ext" extends "TP NSU Lnk IntSTextD"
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
page 69242 "TP NSU Lnk IntDTextS"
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
pageextension 69243 "TP NSU Lnk IntDTextS Ext" extends "TP NSU Lnk IntDTextS"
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
page 69243 "TP NSU Lnk ThreeD"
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
pageextension 69244 "TP NSU Lnk ThreeD Ext" extends "TP NSU Lnk ThreeD"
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

// local object: the host whose two parts link a Code part field to a Text host field.
page 69244 "TP NSU Lnk CodeName"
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
                SubPageLink = "Code Field" = field("Name Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Name Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk CodeName.
pageextension 69245 "TP NSU Lnk CodeName Ext" extends "TP NSU Lnk CodeName"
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

// local object: the host whose two parts link a Text part field to a Code host field.
page 69245 "TP NSU Lnk NameCode"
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
                SubPageLink = "Name Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Name Field" = field("Code Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk NameCode.
pageextension 69246 "TP NSU Lnk NameCode Ext" extends "TP NSU Lnk NameCode"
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

// local object: the host with editable fields whose two parts link on one Code entry.
page 69246 "TP NSU Lnk CodeW"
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
                field(HostCode; Rec."Code Field") { ApplicationArea = All; }
                field(HostName; Rec."Name Field") { ApplicationArea = All; }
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk CodeW.
pageextension 69247 "TP NSU Lnk CodeW Ext" extends "TP NSU Lnk CodeW"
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

// local object: the host whose two parts link on one Enum entry with the same value.
page 69247 "TP NSU Lnk EnumS"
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
                SubPageLink = "Status Field" = field("Status Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Status Field" = field("Status Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk EnumS.
pageextension 69248 "TP NSU Lnk EnumS Ext" extends "TP NSU Lnk EnumS"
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

// local object: the host whose two parts link on one Date entry with the same value.
page 69248 "TP NSU Lnk DateS"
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
                SubPageLink = "Date Field" = field("Date Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Date Field" = field("Date Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk DateS.
pageextension 69249 "TP NSU Lnk DateS Ext" extends "TP NSU Lnk DateS"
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

// local object: the host whose two parts link on one Guid entry with the same value.
page 69249 "TP NSU Lnk GuidS"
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
                SubPageLink = "Guid Field" = field("Guid Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Guid Field" = field("Guid Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk GuidS.
pageextension 69250 "TP NSU Lnk GuidS Ext" extends "TP NSU Lnk GuidS"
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

// local object: the host whose two parts link on one Decimal entry with the same value.
page 69260 "TP NSU Lnk DecS"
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
                SubPageLink = "Decimal Field" = field("Decimal Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "Decimal Field" = field("Decimal Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk DecS.
pageextension 69251 "TP NSU Lnk DecS Ext" extends "TP NSU Lnk DecS"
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

// local object: the host whose two parts link on one BigInteger entry with the same value.
page 69261 "TP NSU Lnk BigS"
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
                SubPageLink = "BigInteger Field" = field("BigInteger Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Link Box")
            {
                ApplicationArea = All;
                SubPageLink = "BigInteger Field" = field("BigInteger Field");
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk BigS.
pageextension 69252 "TP NSU Lnk BigS Ext" extends "TP NSU Lnk BigS"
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

// local object: the host whose subform stands in a group, linked on one Code entry.
page 69262 "TP NSU Lnk Group"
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
            group(Inner)
            {
                part(Lines; "TP NSU Link Lines")
                {
                    ApplicationArea = All;
                    SubPageLink = "Code Field" = field("Code Field");
                }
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk Group.
pageextension 69253 "TP NSU Lnk Group Ext" extends "TP NSU Lnk Group"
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

// local object: the host whose subform control has a Caption, linked on one Code entry.
page 69263 "TP NSU Lnk Capt"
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
                Caption = 'Lines';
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

// local object: a logged OnAfterGetCurrRecord and an action for TP NSU Lnk Capt.
pageextension 69255 "TP NSU Lnk Capt Ext" extends "TP NSU Lnk Capt"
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
