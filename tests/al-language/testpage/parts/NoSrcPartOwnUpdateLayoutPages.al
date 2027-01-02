// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: ALT Universal (60000), TP NSU Link Row (69231), TP NSU Log (62468)
//
// The pages of the Hop_* and Lay_* cells of NoSrcPartOwnUpdate.al (al-runner issue 12885): Document hosts that differ in the
// set and the place of their linked parts. Every part logs its own marker with the "Line No." of the row the trigger ran for;
// every host logs H<n> from OnAfterGetRecord and X<n> from the OnAfterGetCurrRecord of its page extension, <n> the host row.

// local object: a linked part with a logged OnAfterGetRecord, marker SubAGR.
page 94000 "TP NSU Lay Sub"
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
        Log.Add('SubAGR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked part with a logged OnAfterGetCurrRecord, marker BoxAGCR.
page 94001 "TP NSU Lay Box"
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
        Log.Add('BoxAGCR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked part with a logged OnAfterGetCurrRecord, marker Box2AGCR.
page 94002 "TP NSU Lay Box2"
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
        Log.Add('Box2AGCR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked part with a logged OnAfterGetCurrRecord, marker IntAGCR.
page 94003 "TP NSU Lay IntBox"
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
        Log.Add('IntAGCR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked part with a logged OnAfterGetCurrRecord, marker PkAGCR.
page 94004 "TP NSU Lay PkBox"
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
        Log.Add('PkAGCR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a linked part with a logged OnAfterGetRecord, marker PkSubAGR.
page 94005 "TP NSU Lay PkSub"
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
        Log.Add('PkSubAGR' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: the host with a subform and a FactBox, both Code over Code.
page 94010 "TP NSU Lay Both Doc"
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
            part(Lines; "TP NSU Lay Sub")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay Both Doc.
pageextension 94010 "TP NSU Lay Both Ext" extends "TP NSU Lay Both Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with the subform only.
page 94011 "TP NSU Lay SubOnly Doc"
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
            part(Lines; "TP NSU Lay Sub")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay SubOnly Doc.
pageextension 94011 "TP NSU Lay SubOnly Ext" extends "TP NSU Lay SubOnly Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with the FactBox only.
page 94012 "TP NSU Lay BoxOnly Doc"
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
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay BoxOnly Doc.
pageextension 94012 "TP NSU Lay BoxOnly Ext" extends "TP NSU Lay BoxOnly Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform and two FactBoxes.
page 94013 "TP NSU Lay Three Doc"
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
            part(Lines; "TP NSU Lay Sub")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
            part(Box2; "TP NSU Lay Box2")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay Three Doc.
pageextension 94013 "TP NSU Lay Three Ext" extends "TP NSU Lay Three Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform with a Caption and a FactBox.
page 94014 "TP NSU Lay Capt Doc"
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
            part(Lines; "TP NSU Lay Sub")
            {
                ApplicationArea = All;
                Caption = 'Linked Lines';
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay Capt Doc.
pageextension 94014 "TP NSU Lay Capt Ext" extends "TP NSU Lay Capt Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform in a plain group and a FactBox.
page 94015 "TP NSU Lay Group Doc"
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
            group(PartGroup)
            {
                part(Lines; "TP NSU Lay Sub")
                {
                    ApplicationArea = All;
                    SubPageLink = "Code Field" = field("Code Field");
                }
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay Group Doc.
pageextension 94015 "TP NSU Lay Group Ext" extends "TP NSU Lay Group Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform, a FactBox and a second FactBox linked Integer over Integer, the value the same on every host row.
page 94016 "TP NSU Lay IntSib Doc"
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
            part(Lines; "TP NSU Lay Sub")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
            part(IntBox; "TP NSU Lay IntBox")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay IntSib Doc.
pageextension 94016 "TP NSU Lay IntSib Ext" extends "TP NSU Lay IntSib Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform, a FactBox and a second FactBox linked on the host primary key.
page 94017 "TP NSU Lay KeyBox Doc"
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
            part(Lines; "TP NSU Lay Sub")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
            {
                ApplicationArea = All;
                SubPageLink = "Code Field" = field("Code Field");
            }
            part(PkBox; "TP NSU Lay PkBox")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Entry No.");
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('HostOpen');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay KeyBox Doc.
pageextension 94017 "TP NSU Lay KeyBox Ext" extends "TP NSU Lay KeyBox Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}

// local object: the host with a subform linked on the host primary key and a FactBox linked Code over Code.
page 94018 "TP NSU Lay KeySub Doc"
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
            part(PkLines; "TP NSU Lay PkSub")
            {
                ApplicationArea = All;
                SubPageLink = "Integer Field" = field("Entry No.");
            }
        }
        area(FactBoxes)
        {
            part(Box; "TP NSU Lay Box")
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
        Log.Add('H' + Format(Rec."Entry No."));
    end;

    var
        Log: Codeunit "TP NSU Log";
}

// local object: a logged OnAfterGetCurrRecord for TP NSU Lay KeySub Doc.
pageextension 94018 "TP NSU Lay KeySub Ext" extends "TP NSU Lay KeySub Doc"
{
    trigger OnAfterGetCurrRecord()
    begin
        ExtLog.Add('X' + Format(Rec."Entry No."));
    end;

    var
        ExtLog: Codeunit "TP NSU Log";
}
