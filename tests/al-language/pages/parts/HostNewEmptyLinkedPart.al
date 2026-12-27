// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-new-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001)
// local object: the host page type, the part's link and area, and the page triggers of host and part are under test.
// Probe (al-runner issue 12042): New() on a host page whose linked ListPart then shows no row. Which triggers of the part run
//   (OnNewRecord, OnAfterGetCurrRecord), how often, with which Rec, and in which order with the triggers of the host? Does the way the
//   host was opened decide that?
//   Measured before: PAGCardNewEmptyPartRTests.Codeunit.al (HostNewWithEmptyPartTrace: a Card, OpenEdit on a stored row),
//   QjPartPropagation.al (QN_EmptyPart_*: OpenNew and the moves of the host) and NewHostUnlinkedPartRoutes.al (a part without a link: which
//   call inserts the host, not the part's triggers).
// Cells: the test name is HostNew_Host_Route[_Key].
//   Host: Card, Document, ListPlus, List, Worksheet = a content part linked by field("No."). The other hosts are Documents: DocConst and
//     DocFilter = link by const and by filter, DocNoLink = no link, DocFactBox = the part in the FactBoxes, DocFindRec = the part page has
//     OnFindRecord too, DocPartExt = the part page has OnAfterGetCurrRecord only in a page extension.
//     Event subscribers (static, in codeunit "HNE Subs"): DocPartSub = on OnNewRecord, OnAfterGetRecord and OnAfterGetCurrRecord of the part
//     page, which has these triggers too; DocPartSubOnly = the same, but the part page has no OnAfterGetCurrRecord itself; DocTabSub = on
//     insert, modify and delete of the part's source table; DocHostSub = on OnNewRecord and OnAfterGetCurrRecord of the host page.
//   Route: OpenNew (no New() after it), OpenNewNew = OpenNew, New(); TypedNew = OpenNew, a key typed, New();
//     EditEmpty / EditRow = OpenEdit, New(); ViewEmpty / ViewRow = OpenView, New(); ViewActEmpty / ViewActRow = the built-in View action of
//     a list page with CardPageId, the host caught by Trap, New(); EditActEmpty / EditActRow = the same with the Edit action;
//     RunEmpty / RunRow = Page.Run, the host caught by Trap, New(); ModalEmpty / ModalRow = Page.RunModal, New() in the handler.
//     Empty = no host is stored; Row = host H1 is stored without lines; Lines = host H1 is stored with two lines.
//   Key: the key of the new host is typed after New().
// Observed: open, new, key and close = the triggers since the step before, and the number of stored hosts and lines.
// Log: N / C = OnNewRecord / OnAfterGetCurrRecord of the host page with Rec."No."; I = OnInsert of the host table; p.O = OnOpenPage of the part;
//   p.F = its OnFindRecord (DocFindRec); p.N = its OnNewRecord with the link value of Rec and of xRec; p.R / p.C = its OnAfterGetRecord /
//   OnAfterGetCurrRecord with the link value and Line No. of Rec. s.N / s.R / s.C = the subscribers of the part page, with the same values;
//   s.I / s.M / s.D = the subscribers of the part's table; h.N / h.C = the subscribers of the host page.
// Results: still measuring; every test ends with Observer.Finish, so it fails and prints what BC answers.
// Not measured: a host with more than one part, a part with a SourceTableView, a temporary source table, a CardPart, a manually
//   bound subscriber, a subscriber in another app, a page extension from another app, RunModal on another type than Document, a NavigatePage or StandardDialog host.
// BC versions: 27.5, 28.5, 29.0

table 85273 "HNE Host"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Name; Text[30]) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('I:' + "No.");
    end;
}

table 85274 "HNE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }
}

table 85275 "HNE Line Sub"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Host No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Descr; Text[30]) { }
    }

    keys
    {
        key(PK; "Host No.", "Line No.") { Clustered = true; }
    }
}

page 85273 "HNE Lines Trace"
{
    PageType = ListPart;
    SourceTable = "HNE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85274 "HNE Lines Find"
{
    PageType = ListPart;
    SourceTable = "HNE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnFindRecord(Which: Text): Boolean
    var
        Found: Boolean;
    begin
        Found := Rec.Find(Which);
        Log.Add('p.F:' + Which + '=' + Format(Found, 0, 9));
        exit(Found);
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85275 "HNE Lines Ext"
{
    PageType = ListPart;
    SourceTable = "HNE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85294 "HNE Lines Sub"
{
    PageType = ListPart;
    SourceTable = "HNE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85295 "HNE Lines Sub Only"
{
    PageType = ListPart;
    SourceTable = "HNE Line";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85296 "HNE Lines Tab"
{
    PageType = ListPart;
    SourceTable = "HNE Line Sub";
    AutoSplitKey = true;
    DelayedInsert = true;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DescrCtl; Rec.Descr) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('p.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

pageextension 85276 "HNE Lines Ext Curr" extends "HNE Lines Ext"
{
    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85277 "HNE Card"
{
    PageType = Card;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85278 "HNE Document"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85279 "HNE ListPlus"
{
    PageType = ListPlus;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85280 "HNE List"
{
    PageType = List;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85281 "HNE Worksheet"
{
    PageType = Worksheet;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85282 "HNE DocConst"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = const('K1'); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85283 "HNE DocFilter"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = filter('K1' | 'K2'); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85284 "HNE DocNoLink"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85285 "HNE DocFactBox"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85286 "HNE DocFindRec"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Find") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85287 "HNE DocPartExt"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Ext") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85288 "HNE DocPartSub"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Sub") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85289 "HNE DocPartSubOnly"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Sub Only") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85290 "HNE DocTabSub"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Tab") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85291 "HNE DocHostSub"
{
    PageType = Document;
    SourceTable = "HNE Host";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
                field(NameCtl; Rec.Name) { ApplicationArea = All; }
            }
            part(Lines; "HNE Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 85292 "HNE Card Choice"
{
    PageType = List;
    SourceTable = "HNE Host";
    CardPageId = "HNE Card";
    Editable = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

page 85293 "HNE Document Choice"
{
    PageType = List;
    SourceTable = "HNE Host";
    CardPageId = "HNE Document";
    Editable = false;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(NoCtl; Rec."No.") { ApplicationArea = All; }
            }
        }
    }
}

codeunit 85298 "HNE Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub", 'OnNewRecordEvent', '', false, false)]
    local procedure SubOnNew(var Rec: Record "HNE Line"; BelowxRec: Boolean; var xRec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure SubOnGet(var Rec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure SubOnCurr(var Rec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub Only", 'OnNewRecordEvent', '', false, false)]
    local procedure SubOnlyOnNew(var Rec: Record "HNE Line"; BelowxRec: Boolean; var xRec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.N:' + Rec."Host No." + '/x=' + xRec."Host No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub Only", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure SubOnlyOnGet(var Rec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.R:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE Lines Sub Only", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure SubOnlyOnCurr(var Rec: Record "HNE Line")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.C:' + Rec."Host No." + '/' + Format(Rec."Line No."));
    end;

    [EventSubscriber(ObjectType::Table, Database::"HNE Line Sub", 'OnAfterInsertEvent', '', false, false)]
    local procedure TabOnInsert(var Rec: Record "HNE Line Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.I:' + Rec."Host No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"HNE Line Sub", 'OnAfterModifyEvent', '', false, false)]
    local procedure TabOnModify(var Rec: Record "HNE Line Sub"; var xRec: Record "HNE Line Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.M:' + Rec."Host No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"HNE Line Sub", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TabOnDelete(var Rec: Record "HNE Line Sub"; RunTrigger: Boolean)
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('s.D:' + Rec."Host No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE DocHostSub", 'OnNewRecordEvent', '', false, false)]
    local procedure HostOnNew(var Rec: Record "HNE Host"; BelowxRec: Boolean; var xRec: Record "HNE Host")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('h.N:' + Rec."No.");
    end;

    [EventSubscriber(ObjectType::Page, Page::"HNE DocHostSub", 'OnAfterGetCurrRecordEvent', '', false, false)]
    local procedure HostOnCurr(var Rec: Record "HNE Host")
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('h.C:' + Rec."No.");
    end;
}

codeunit 85299 "HNE Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(StoredHost: Boolean; LineCount: Integer)
    var
        Host: Record "HNE Host";
        Line: Record "HNE Line";
        LineSub: Record "HNE Line Sub";
        LineNo: Integer;
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        LineSub.DeleteAll();
        if StoredHost then begin
            Host."No." := 'H1';
            Host.Insert();
        end;
        for LineNo := 1 to LineCount do begin
            Line."Host No." := 'H1';
            Line."Line No." := LineNo * 10000;
            Line.Insert();
        end;
        Log.Reset();
        Clear(Observer);
    end;

    local procedure State(): Text
    var
        Host: Record "HNE Host";
        Line: Record "HNE Line";
        LineSub: Record "HNE Line Sub";
    begin
        exit('[' + Log.Take() + '] hosts=' + Format(Host.Count()) + ' lines=' + Format(Line.Count() + LineSub.Count()));
    end;

    [ModalPageHandler]
    procedure DocumentHandler(var P: TestPage "HNE Document")
    begin
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
    end;

    [Test]
    procedure HostNew_Card_OpenNew()
    // CLAIM: a Card with a linked part, opened with OpenNew, without New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_OpenNewNew()
    // CLAIM: a Card with a linked part, opened with OpenNew, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_TypedNew()
    // CLAIM: a Card with a linked part, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_EditEmpty()
    // CLAIM: a Card with a linked part, opened with OpenEdit, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_EditRow()
    // CLAIM: a Card with a linked part, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_ViewEmpty()
    // CLAIM: a Card with a linked part, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_ViewRow()
    // CLAIM: a Card with a linked part, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_RunEmpty()
    // CLAIM: a Card with a linked part, opened by Page.Run, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE Card");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_RunRow()
    // CLAIM: a Card with a linked part, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE Card");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_ViewActEmpty()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_ViewActRow()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(true, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_EditActEmpty()
    // CLAIM: a Card with a linked part, opened by the Edit action of a list, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_EditActRow()
    // CLAIM: a Card with a linked part, opened by the Edit action of a list, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(true, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_OpenNew()
    // CLAIM: a Document with a linked part, opened with OpenNew, without New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_OpenNewNew()
    // CLAIM: a Document with a linked part, opened with OpenNew, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_TypedNew()
    // CLAIM: a Document with a linked part, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditEmpty()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditRow()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewEmpty()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewRow()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_RunEmpty()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE Document");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_RunRow()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE Document");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewActEmpty()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewActRow()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditActEmpty()
    // CLAIM: a Document with a linked part, opened by the Edit action of a list, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditActRow()
    // CLAIM: a Document with a linked part, opened by the Edit action of a list, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_OpenNew()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, without New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_OpenNewNew()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_TypedNew()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_EditEmpty()
    // CLAIM: a ListPlus with a linked part, opened with OpenEdit, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_EditRow()
    // CLAIM: a ListPlus with a linked part, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_ViewEmpty()
    // CLAIM: a ListPlus with a linked part, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_ViewRow()
    // CLAIM: a ListPlus with a linked part, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_RunEmpty()
    // CLAIM: a ListPlus with a linked part, opened by Page.Run, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE ListPlus");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_ListPlus_RunRow()
    // CLAIM: a ListPlus with a linked part, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE ListPlus");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_OpenNew()
    // CLAIM: a List with a linked part, opened with OpenNew, without New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_OpenNewNew()
    // CLAIM: a List with a linked part, opened with OpenNew, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_TypedNew()
    // CLAIM: a List with a linked part, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_EditEmpty()
    // CLAIM: a List with a linked part, opened with OpenEdit, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_EditRow()
    // CLAIM: a List with a linked part, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_ViewEmpty()
    // CLAIM: a List with a linked part, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_ViewRow()
    // CLAIM: a List with a linked part, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_RunEmpty()
    // CLAIM: a List with a linked part, opened by Page.Run, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE List");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_List_RunRow()
    // CLAIM: a List with a linked part, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE List";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE List");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_EditEmpty()
    // CLAIM: a Worksheet with a linked part, opened with OpenEdit, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(false, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_EditRow()
    // CLAIM: a Worksheet with a linked part, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_ViewEmpty()
    // CLAIM: a Worksheet with a linked part, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_ViewRow()
    // CLAIM: a Worksheet with a linked part, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_RunEmpty()
    // CLAIM: a Worksheet with a linked part, opened by Page.Run, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE Worksheet");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Worksheet_RunRow()
    // CLAIM: a Worksheet with a linked part, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Worksheet";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE Worksheet");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocConst_TypedNew()
    // CLAIM: a Document whose part has a const link, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocConst";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocConst_EditRow()
    // CLAIM: a Document whose part has a const link, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocConst";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocConst_ViewEmpty()
    // CLAIM: a Document whose part has a const link, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocConst";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFilter_TypedNew()
    // CLAIM: a Document whose part has a filter link, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFilter";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFilter_EditRow()
    // CLAIM: a Document whose part has a filter link, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFilter";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFilter_ViewEmpty()
    // CLAIM: a Document whose part has a filter link, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFilter";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocNoLink_TypedNew()
    // CLAIM: a Document whose part has no link, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocNoLink";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocNoLink_EditRow()
    // CLAIM: a Document whose part has no link, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocNoLink";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocNoLink_ViewEmpty()
    // CLAIM: a Document whose part has no link, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocNoLink";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFactBox_TypedNew()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFactBox";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFactBox_EditRow()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFactBox";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFactBox_ViewEmpty()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFactBox";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFindRec_TypedNew()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFindRec";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFindRec_EditRow()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFindRec";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocFindRec_ViewEmpty()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocFindRec";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartExt_TypedNew()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartExt";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartExt_EditRow()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartExt";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartExt_ViewEmpty()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartExt";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSub_TypedNew()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSub";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSub_EditRow()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSub";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSub_ViewEmpty()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSub";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSub_ViewRow()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSub";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSub_RunRow()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSub";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE DocPartSub");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_TypedNew()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSubOnly";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_EditRow()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSubOnly";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_ViewEmpty()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSubOnly";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_ViewRow()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSubOnly";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_RunRow()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocPartSubOnly";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE DocPartSubOnly");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocTabSub_TypedNew()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocTabSub";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocTabSub_EditRow()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocTabSub";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocTabSub_ViewEmpty()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocTabSub";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocTabSub_ViewRow()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocTabSub";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocTabSub_RunRow()
    // CLAIM: a Document whose part has a source table with subscribers, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocTabSub";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE DocTabSub");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocHostSub_TypedNew()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenNew, a key typed, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocHostSub";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocHostSub_EditRow()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenEdit, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocHostSub";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocHostSub_ViewEmpty()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenView, then New(), no host stored: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocHostSub";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocHostSub_ViewRow()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenView, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocHostSub";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_DocHostSub_RunRow()
    // CLAIM: a Document whose own page events have subscribers, opened by Page.Run, then New(), a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE DocHostSub";
    begin
        Initialize(true, 0);
        P.Trap();
        Page.Run(Page::"HNE DocHostSub");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure HostNew_Document_ModalEmpty()
    // CLAIM: a Document with a linked part, opened by Page.RunModal, New() in the handler, no host stored: measuring: the triggers of host and part, and the stored hosts.
    begin
        Initialize(false, 0);
        Page.RunModal(Page::"HNE Document");
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure HostNew_Document_ModalRow()
    // CLAIM: a Document with a linked part, opened by Page.RunModal, New() in the handler, a stored host without lines: measuring: the triggers of host and part, and the stored hosts.
    begin
        Initialize(true, 0);
        Page.RunModal(Page::"HNE Document");
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditLines()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host with two lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 2);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewLines()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), a stored host with two lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 2);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_RunLines()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), a stored host with two lines: measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 2);
        P.Trap();
        Page.Run(Page::"HNE Document");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_OpenNewNew_Key()
    // CLAIM: a Document with a linked part, opened with OpenNew, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_TypedNew_Key()
    // CLAIM: a Document with a linked part, opened with OpenNew, a key typed, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_EditRow_Key()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host without lines, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        P.OpenEdit();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewEmpty_Key()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewActEmpty_Key()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_ViewActRow_Key()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), a stored host without lines, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Document_RunEmpty_Key()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.Trap();
        Page.Run(Page::"HNE Document");
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_TypedNew_Key()
    // CLAIM: a Card with a linked part, opened with OpenNew, a key typed, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.NoCtl.SetValue('N1');
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;

    [Test]
    procedure HostNew_Card_ViewActEmpty_Key()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), no host stored, a key typed after New(): measuring: the triggers of host and part, and the stored hosts.
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Finish();
    end;
}
