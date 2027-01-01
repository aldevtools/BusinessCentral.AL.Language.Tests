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
//   Key: the key of the new host is typed after New(). Key2: after that New() again, and a key typed again.
// Observed: open, new, key and close = the triggers since the step before, and the number of stored hosts and lines.
// Log: N / C = OnNewRecord / OnAfterGetCurrRecord of the host page with Rec."No."; I = OnInsert of the host table; p.O = OnOpenPage of the part;
//   p.F = its OnFindRecord (DocFindRec); p.N = its OnNewRecord with the link value of Rec and of xRec; p.R / p.C = its OnAfterGetRecord /
//   OnAfterGetCurrRecord with the link value and Line No. of Rec. s.N / s.R / s.C = the subscribers of the part page, with the same values;
//   s.I / s.M / s.D = the subscribers of the part's table; h.N / h.C = the subscribers of the host page.
// Results (27.5, 28.5 and 29.0 alike):
//   New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, for every host, route, link, area, page
//   extension and subscriber here. A host whose key was typed before it is stored first (I:N1).
//   A key typed after New() runs OnNewRecord and OnAfterGetCurrRecord of the empty part, both with a blank link value: 6 times each on a
//   Document or Card opened for edit (OpenNew, OpenEdit, Page.Run), 2 times each on a Document opened for view (OpenView, or the View action).
//   The new host is stored at Close.
//   The open: an empty part runs OnNewRecord and OnAfterGetCurrRecord 3 times on a host opened for edit and once on a host opened for view
//   (a Worksheet: 3 times with OpenView too) or in the FactBoxes. A key typed after OpenNew adds the same number again, but none for a
//   const or filter link. A part with lines runs OnAfterGetRecord and OnAfterGetCurrRecord, and no OnNewRecord.
//   Static subscribers run right after the trigger they subscribe to, as often as it runs, and also when the page has no such trigger.
//   The View and the Edit action of a list page without a row open no page: New() on the trapped page raises "The TestPage is not open."
//   Key2: the second New() stores the first new host; both steps run the same triggers as the first time.
// Further tests (HostNew_Call*, HostNew_PartProp*, HostNew_LinkValidate*; fixtures in HostNewEmptyLinkedPartCalls.al):
//   the calls after New() (host action, part action, part read, part New(), a value in a part line, a host field), a part with a
//   SourceTableView, without AutoSplitKey or DelayedInsert, temporary or with a disabled control, two parts, OnValidate on the link field.
//   Observed on 28.5.
// Not measured: a CardPart, a manually bound subscriber, a subscriber in another app, a page extension from another app, RunModal
//   on another type than Document, a NavigatePage or StandardDialog host; for the calls after New(): subscribers and page extensions
//   on the part (the further fixtures have none).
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
        LineCall: Record "HNE Line Call";
        LineVal: Record "HNE Line Val";
        LineNo: Integer;
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        LineSub.DeleteAll();
        LineCall.DeleteAll();
        LineVal.DeleteAll();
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
        LineCall: Record "HNE Line Call";
        LineVal: Record "HNE Line Val";
    begin
        exit('[' + Log.Take() + '] hosts=' + Format(Host.Count()) + ' lines=' +
            Format(Line.Count() + LineSub.Count() + LineCall.Count() + LineVal.Count()));
    end;

    // Host H1 with one line in "HNE Line Call". Filled = the line also has Kind, Amount and Flag.
    local procedure InitializeCall(Filled: Boolean)
    var
        LineCall: Record "HNE Line Call";
    begin
        Initialize(true, 0);
        LineCall."Host No." := 'H1';
        LineCall."Line No." := 10000;
        LineCall.Descr := 'L1';
        if Filled then begin
            LineCall.Kind := 'B';
            LineCall.Amount := 5;
            LineCall.Flag := true;
        end;
        LineCall.Insert();
        Log.Reset();
    end;

    local procedure Step(Name: Text; Trace: Text; Hosts: Integer; Lines: Integer)
    begin
        Observer.Observe(Name, State());
        Observer.Expect(Name, '[' + Trace + '] hosts=' + Format(Hosts) + ' lines=' + Format(Lines));
    end;

    // One part round: OnNewRecord and OnAfterGetCurrRecord of the part, with its link value and the one of xRec.
    local procedure Round(Link: Text; XLink: Text): Text
    begin
        exit('p.N:' + Link + '/x=' + XLink + ';p.C:' + Link + '/0;');
    end;

    // Three rounds; xRec of the second one has a blank link value.
    local procedure Rounds(Link: Text; XLink: Text): Text
    begin
        exit(Round(Link, XLink) + Round(Link, '') + Round(Link, XLink));
    end;

    // The three rounds of a part that has OnAfterGetCurrRecord and no OnNewRecord.
    local procedure CurrRounds(): Text
    begin
        exit('p.C:/0;p.C:/0;p.C:/0;');
    end;

    // What a part's or host's DumpAct logs for a blank Rec.
    local procedure Blank(Tag: Text): Text
    begin
        exit(Tag + ':h=,l=0,d=,k=,a=0,f=false;');
    end;

    // The open of a Document, Card or ListPlus for edit on host H1 with one line.
    local procedure OpenedRow(): Text
    begin
        exit('p.O;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;');
    end;

    local procedure ControlState(Value: Text; IsVisible: Boolean; IsEnabled: Boolean; IsEditable: Boolean): Text
    begin
        exit('<' + Value + '>' + Format(IsVisible, 0, 9) + Format(IsEnabled, 0, 9) + Format(IsEditable, 0, 9));
    end;

    [Test]
    procedure HostNew_Call_OpenNewNew_ControlRead_RunsPart3Times()
    // CLAIM: after OpenNew and New(), the first read of a control of the empty part stores the host and runs the part's two triggers 3 times each.
    var
        P: TestPage "HNE Call Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        P.New();
        Step('new', 'p.O;N:;C:;' + Rounds('', '') + 'N:;C:;', 0, 0);
        Observer.Observe('control', ControlState(P.Lines.DescrCtl.Value + '|' + P.Lines.KindCtl.Value + '|' + P.Lines.LineCtl.Value,
            P.Lines.DescrCtl.Visible(), P.Lines.DescrCtl.Enabled(), P.Lines.DescrCtl.Editable()));
        Observer.Expect('control', '<||0>truetruetrue');
        Step('read', 'I:;' + Rounds('', ''), 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropView_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part with SourceTableView = where(const) on a Document opened with OpenNew: the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call View";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropSort_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part with SourceTableView = sorting(...) order(descending): the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call Sort";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropNoSplit_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part without AutoSplitKey: the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call NoSplit";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropNoDelay_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part without DelayedInsert: the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call NoDelay";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropTemporary_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part with SourceTableTemporary: the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call Temp";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_PartPropDisabled_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a part control with Enabled = false: the key typed after New() runs the part's two triggers 6 times each.
    var
        P: TestPage "HNE Call Disabled";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Step('open', 'p.O;N:;C:;' + Rounds('', ''), 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', '') + Rounds('', ''), 0, 0);
        P.Close();
        Step('close', 'I:N1;', 1, 0);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRowLine_EveryActionAndKey()
    // CLAIM: on a stored host with a line, New() runs no part trigger; the host action runs 3 rounds and sees a blank part Rec, the part action stores the host and runs 3 rounds before and after it, and a key typed after that runs nothing.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(true);
        P.OpenEdit();
        Step('open', OpenedRow(), 1, 1);
        P.DumpAct.Invoke();
        Step('before', 'proc:h=H1,l=10000,d=L1,k=B,a=5,f=true;C:H1;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;', 1, 1);
        P.New();
        Step('new', 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.DumpAct.Invoke();
        Step('proc2', Blank('proc') + 'C:;' + Rounds('', 'H1'), 2, 1);
        Observer.Observe('control', ControlState(P.Lines.DescrCtl.Value + '|' + P.Lines.KindCtl.Value + '|' + P.Lines.LineCtl.Value,
            P.Lines.DescrCtl.Visible(), P.Lines.DescrCtl.Enabled(), P.Lines.DescrCtl.Editable()));
        Observer.Expect('control', '<||0>truetruetrue');
        P.NoCtl.SetValue('N1');
        Step('key', '', 2, 1);
        P.DumpAct.Invoke();
        Step('kproc', Blank('proc') + 'C:;' + Rounds('', 'H1'), 2, 1);
        P.Lines.DumpAct.Invoke();
        Step('kact', Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallCurrOnly_EditRowLine_EveryActionAndKey()
    // CLAIM: the same calls with a part that has OnAfterGetCurrRecord and no OnNewRecord run that trigger in the same places.
    var
        P: TestPage "HNE Call CurrOnly";
    begin
        InitializeCall(true);
        P.OpenEdit();
        Step('open', 'C:H1;p.C:H1/10000;', 1, 1);
        P.DumpAct.Invoke();
        Step('before', 'proc:h=H1,l=10000,d=L1,k=B,a=5,f=true;C:H1;p.C:H1/10000;', 1, 1);
        P.New();
        Step('new', 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', CurrRounds() + Blank('proc'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + CurrRounds() + Blank('act') + CurrRounds(), 2, 1);
        P.DumpAct.Invoke();
        Step('proc2', Blank('proc') + 'C:;' + CurrRounds(), 2, 1);
        Observer.Observe('control', ControlState(P.Lines.DescrCtl.Value + '|' + P.Lines.KindCtl.Value + '|' + P.Lines.LineCtl.Value,
            P.Lines.DescrCtl.Visible(), P.Lines.DescrCtl.Enabled(), P.Lines.DescrCtl.Editable()));
        Observer.Expect('control', '<||0>truetruetrue');
        P.NoCtl.SetValue('N1');
        Step('key', '', 2, 1);
        P.DumpAct.Invoke();
        Step('kproc', Blank('proc') + 'C:;' + CurrRounds(), 2, 1);
        P.Lines.DumpAct.Invoke();
        Step('kact', Blank('act') + CurrRounds(), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_ViewRowLine_PartActionFirst_RunsRoundBeforeAndAfter()
    // CLAIM: on a host opened for view, the part action after New() runs one round before and one after it, and the host stays unstored.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(true);
        P.OpenView();
        Step('open', OpenedRow(), 1, 1);
        P.New();
        Step('new', 'N:;C:;', 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', Round('', '') + Blank('act') + Round('', ''), 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Blank('proc'), 1, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_ViewRowNoLine_HostActionAroundNew_PartRecBlankAfterNew()
    // CLAIM: on a host opened for view whose part shows no line, the part holds the link value before New() and a blank record after it.
    var
        P: TestPage "HNE Call Document";
    begin
        Initialize(true, 0);
        P.OpenView();
        Step('open', 'p.O;C:H1;' + Round('H1', ''), 1, 0);
        P.DumpAct.Invoke();
        Step('before', 'proc:h=H1,l=0,d=,k=,a=0,f=false;C:H1;' + Round('H1', ''), 1, 0);
        P.New();
        Step('new', 'N:;C:;', 1, 0);
        P.DumpAct.Invoke();
        Step('proc', Round('', '') + Blank('proc'), 1, 0);
        P.Lines.DumpAct.Invoke();
        Step('act', Blank('act') + Round('', ''), 1, 0);
        P.DumpAct.Invoke();
        Step('proc2', Blank('proc'), 1, 0);
        P.Close();
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_LinkValidate_OpenNewNew_Key_Line()
    // CLAIM: with OnValidate on the part's link field, the key after New() runs it 4 times, and the first value in a part line stores the host and runs it twice more.
    var
        P: TestPage "HNE Call Val";
        Validate: Text;
    begin
        Initialize(false, 0);
        Validate := 't.V:/0//x=;';
        P.OpenNew();
        Step('open', 'N:;C:;' + Validate + Validate, 0, 0);
        P.New();
        Step('new', 'N:;C:;', 0, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Validate + Validate + Validate + Validate, 0, 0);
        P.Lines.DescrCtl.SetValue('x');
        Step('line', 'I:N1;t.V:N1/0//x=;t.V:N1/0//x=;', 1, 0);
        P.Close();
        Step('close', 't.I:N1/10000;', 1, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_LinkValidate_EditRowNew_Key_Line()
    // CLAIM: the same on a stored host opened with OpenEdit.
    var
        P: TestPage "HNE Call Val";
        Validate: Text;
    begin
        Initialize(true, 0);
        Validate := 't.V:/0//x=;';
        P.OpenEdit();
        Step('open', 'C:H1;t.V:H1/0//x=;t.V:H1/0//x=;', 1, 0);
        P.New();
        Step('new', 'N:;C:;', 1, 0);
        P.NoCtl.SetValue('N1');
        Step('key', Validate + Validate + Validate + Validate, 1, 0);
        P.Lines.DescrCtl.SetValue('x');
        Step('line', 'I:N1;t.V:N1/0//x=;t.V:N1/0//x=;', 2, 0);
        P.Close();
        Step('close', 't.I:N1/10000;', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_PartAction_StoresHost()
    // CLAIM: the first part action after New() stores the host; the second one and the host action run 3 rounds after the action only.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Lines.DumpAct.Invoke();
        Step('act2', Blank('act') + Rounds('', 'H1'), 2, 1);
        P.DumpAct.Invoke();
        Step('proc', Blank('proc') + 'C:;' + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_HostActionTwice_RunsPartOnce()
    // CLAIM: the first host action after New() runs the 3 rounds before it and the second one runs no trigger; the host stays unstored.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        P.DumpAct.Invoke();
        Step('proc2', Blank('proc'), 1, 1);
        P.Close();
        Step('close', '', 1, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallCard_EditRow_HostActionThenPartAction()
    // CLAIM: on a Card the host action runs the rounds and the part action then stores the host, as on a Document.
    var
        P: TestPage "HNE Call Card";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.DumpAct.Invoke();
        Step('proc2', Blank('proc') + 'C:;' + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallCard_EditRow_PartActionFirst()
    // CLAIM: on a Card the first part action after New() stores the host.
    var
        P: TestPage "HNE Call Card";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallListPlus_EditRow_HostActionThenPartAction()
    // CLAIM: a ListPlus host behaves as a Document for the host action and the part action after New().
    var
        P: TestPage "HNE Call ListPlus";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_HostActionThenPartRead()
    // CLAIM: a read of a part control after the host action stores the host and runs the 3 rounds.
    var
        P: TestPage "HNE Call Document";
        Value: Text;
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        Value := P.Lines.DescrCtl.Value;
        Step('read', 'I:;' + Rounds('', 'H1'), 2, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_PartReadBeforeNew_ReadAfterNewRunsNothing()
    // CLAIM: when the part was read before New(), a read after New() runs no trigger and stores no host.
    var
        P: TestPage "HNE Call Document";
        Value: Text;
    begin
        InitializeCall(false);
        P.OpenEdit();
        Value := P.Lines.DescrCtl.Value;
        Step('open', OpenedRow(), 1, 1);
        P.New();
        Step('new', 'N:;C:;', 1, 1);
        Value := P.Lines.DescrCtl.Value;
        Step('read', '', 1, 1);
        P.Close();
        Step('close', '', 1, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_Key_HostFieldStoresHost()
    // CLAIM: the key after New() runs 6 rounds; the next value in a host field stores the host and runs 3 rounds with the new link value.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        P.NameCtl.SetValue('X');
        Step('name', 'I:N1;' + Rounds('N1', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_Key_PartActionStoresHost()
    // CLAIM: after the key, the part action stores the host and runs 3 rounds before and after it, and sees the new link value.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:N1;' + Rounds('N1', 'H1') + 'act:h=N1,l=0,d=,k=,a=0,f=false;' + Rounds('N1', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_Key_PartReadStoresHost()
    // CLAIM: after the key, a read of a part control stores the host and runs 3 rounds.
    var
        P: TestPage "HNE Call Document";
        Value: Text;
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        Value := P.Lines.DescrCtl.Value;
        Step('read', 'I:N1;' + Rounds('N1', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_Key_PartLineValue()
    // CLAIM: after the key, a value typed in a part line stores the host and runs 3 rounds; Close stores the line.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        P.Lines.DescrCtl.SetValue('D');
        Step('line', 'I:N1;' + Rounds('N1', 'H1'), 2, 1);
        P.Close();
        Step('close', '', 2, 2);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_Key_PartNewThenLine()
    // CLAIM: after the key, New() on the part stores the host, runs 3 rounds and one more; the value typed then runs none.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        P.Lines.New();
        Step('lnew', 'I:N1;' + Rounds('N1', 'H1') + Round('N1', 'H1'), 2, 1);
        P.Lines.DescrCtl.SetValue('D');
        Step('line', '', 2, 1);
        P.Close();
        Step('close', '', 2, 2);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallTwoParts_EditRow_HostActionPartActions()
    // CLAIM: with two linked parts each call runs the rounds of both, the first part before the second.
    var
        P: TestPage "HNE Call TwoParts";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'p.C:H1/10000;N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + CurrRounds() + Blank('proc'), 1, 1);
        P.Lines.DumpAct.Invoke();
        Step('act', 'I:;' + Rounds('', 'H1') + CurrRounds() + Blank('act') + Rounds('', 'H1'), 2, 1);
        P.Lines8.DumpAct.Invoke();
        Step('act8', Blank('act') + CurrRounds(), 2, 1);
        P.Close();
        Step('close', '', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallTwoParts_EditRow_Key()
    // CLAIM: with two linked parts the key runs 3 rounds of the first part, 3 of the second, and the same again.
    var
        P: TestPage "HNE Call TwoParts";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'p.C:H1/10000;N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + CurrRounds() + Rounds('', 'H1') + CurrRounds(), 1, 1);
        P.Close();
        Step('close', 'I:N1;', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_HostActionNewKey()
    // CLAIM: after a host action, a second New() runs no part trigger and stores nothing, and the key typed then runs 6 rounds.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.DumpAct.Invoke();
        Step('proc', Rounds('', 'H1') + Blank('proc'), 1, 1);
        P.New();
        Step('new2', 'N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Rounds('', 'H1') + Rounds('', 'H1'), 1, 1);
        P.Close();
        Step('close', 'I:N1;', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_EditRow_CloseOnly_RunsNothing()
    // CLAIM: Close right after New() runs no trigger and stores no host.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenEdit();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.Close();
        Step('close', '', 1, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Call_ViewRow_HostFieldValue_RunsPart2Times()
    // CLAIM: on a host opened for view, a value in a non-key host field after New() runs the part's two triggers twice; Close stores the host with a blank key.
    var
        P: TestPage "HNE Call Document";
    begin
        InitializeCall(false);
        P.OpenView();
        P.New();
        Step('new', OpenedRow() + 'N:;C:;', 1, 1);
        P.NameCtl.SetValue('X');
        Step('name', Round('', '') + Round('', ''), 1, 1);
        P.Close();
        Step('close', 'I:;', 2, 1);
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_CallNewOnly_EditRow_Key_RunsOnNewRecord6Times()
    // CLAIM: a part with OnNewRecord and no OnAfterGetCurrRecord runs it 6 times at the key after New().
    var
        P: TestPage "HNE Call NewOnly";
        Three: Text;
    begin
        InitializeCall(false);
        Three := 'p.N:/x=H1;p.N:/x=;p.N:/x=H1;';
        P.OpenEdit();
        P.New();
        Step('new', 'C:H1;N:;C:;', 1, 1);
        P.NoCtl.SetValue('N1');
        Step('key', Three + Three, 1, 1);
        P.Close();
        Step('close', 'I:N1;', 2, 1);
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure DocumentHandler(var P: TestPage "HNE Document")
    begin
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
    end;

    [Test]
    procedure HostNew_Card_OpenNew_OpenRunsPart3Times()
    // CLAIM: a Card with a linked part, opened with OpenNew, without New(), no host stored: the open runs OnNewRecord and OnAfterGetCurrRecord of the empty part 3 times each, and Close runs nothing.
    var
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_OpenNewNew_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenNew, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_EditEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenEdit, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_RunEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened by Page.Run, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_ViewActEmpty_NoPageOpens()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), no host stored: the action opens no page, so New() on the trapped page raises "The TestPage is not open."
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        asserterror P.New();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('open', '[] hosts=0 lines=0');
        Observer.Expect('error', 'The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_ViewActRow_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_EditActEmpty_NoPageOpens()
    // CLAIM: a Card with a linked part, opened by the Edit action of a list, then New(), no host stored: the action opens no page, so New() on the trapped page raises "The TestPage is not open."
    var
        Choice: TestPage "HNE Card Choice";
        P: TestPage "HNE Card";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        asserterror P.New();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('open', '[] hosts=0 lines=0');
        Observer.Expect('error', 'The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_EditActRow_NewRunsNoPartTrigger()
    // CLAIM: a Card with a linked part, opened by the Edit action of a list, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_OpenNew_OpenRunsPart3Times()
    // CLAIM: a Document with a linked part, opened with OpenNew, without New(), no host stored: the open runs OnNewRecord and OnAfterGetCurrRecord of the empty part 3 times each, and Close runs nothing.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_OpenNewNew_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenNew, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_RunEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewActEmpty_NoPageOpens()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), no host stored: the action opens no page, so New() on the trapped page raises "The TestPage is not open."
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.View().Invoke();
        Observer.Observe('open', State());
        asserterror P.New();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('open', '[] hosts=0 lines=0');
        Observer.Expect('error', 'The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewActRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditActEmpty_NoPageOpens()
    // CLAIM: a Document with a linked part, opened by the Edit action of a list, then New(), no host stored: the action opens no page, so New() on the trapped page raises "The TestPage is not open."
    var
        Choice: TestPage "HNE Document Choice";
        P: TestPage "HNE Document";
    begin
        Initialize(false, 0);
        Choice.OpenView();
        P.Trap();
        Choice.Edit().Invoke();
        Observer.Observe('open', State());
        asserterror P.New();
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('open', '[] hosts=0 lines=0');
        Observer.Expect('error', 'The TestPage is not open.');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditActRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by the Edit action of a list, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_OpenNew_OpenRunsPart3Times()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, without New(), no host stored: the open runs OnNewRecord and OnAfterGetCurrRecord of the empty part 3 times each, and Close runs nothing.
    var
        P: TestPage "HNE ListPlus";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_OpenNewNew_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_EditEmpty_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenEdit, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_RunEmpty_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened by Page.Run, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_ListPlus_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a ListPlus with a linked part, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_OpenNew_OpenRunsPart3Times()
    // CLAIM: a List with a linked part, opened with OpenNew, without New(), no host stored: the open runs OnNewRecord and OnAfterGetCurrRecord of the empty part 3 times each, and Close runs nothing.
    var
        P: TestPage "HNE List";
    begin
        Initialize(false, 0);
        P.OpenNew();
        Observer.Observe('open', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_OpenNewNew_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenNew, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_EditEmpty_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenEdit, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_RunEmpty_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened by Page.Run, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_List_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a List with a linked part, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_EditEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened with OpenEdit, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_RunEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened by Page.Run, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;N:;C:;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Worksheet_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Worksheet with a linked part, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocConst_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a const link, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:K1/x=;p.C:K1/0;p.N:K1/x=;p.C:K1/0;p.N:K1/x=;p.C:K1/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocConst_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a const link, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:K1/x=;p.C:K1/0;p.N:K1/x=;p.C:K1/0;p.N:K1/x=;p.C:K1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocConst_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a const link, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFilter_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a filter link, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFilter_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a filter link, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFilter_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a filter link, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocNoLink_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has no link, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocNoLink_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has no link, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocNoLink_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has no link, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFactBox_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord twice each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFactBox_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFactBox_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part is in the FactBoxes, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFindRec_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.F:=><=false;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.F:=><=false;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFindRec_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.F:=><=false;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocFindRec_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnFindRecord, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartExt_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartExt_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartExt_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has OnAfterGetCurrRecord in a page extension only, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSub_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSub_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSub_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;s.N:/x=;p.C:/0;s.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSub_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSub_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has subscribers beside its triggers, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;p.C:H1/0;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord subscriber 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;s.N:/x=;s.C:/0;p.N:/x=;s.N:/x=;s.C:/0;p.N:/x=;s.N:/x=;s.C:/0;p.N:/x=;s.N:/x=;s.C:/0;p.N:/x=;s.N:/x=;s.C:/0;p.N:/x=;s.N:/x=;s.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord subscriber 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord subscriber once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;s.N:/x=;s.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord subscriber once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocPartSubOnly_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part page has a subscriber to OnAfterGetCurrRecord and no such trigger, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord subscriber 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;p.N:H1/x=;s.N:H1/x=;s.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocTabSub_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocTabSub_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocTabSub_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocTabSub_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a source table with subscribers, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocTabSub_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose part has a source table with subscribers, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocHostSub_TypedNew_NewRunsNoPartTrigger()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenNew, a key typed, then New(), no host stored: the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part, and stores the host typed before it.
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
        Observer.Expect('open', '[p.O;N:;h.N:;C:;h.C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;h.N:;C:;h.C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocHostSub_EditRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenEdit, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;h.C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;h.N:;C:;h.C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocHostSub_ViewEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenView, then New(), no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;h.N:;C:;h.C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocHostSub_ViewRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose own page events have subscribers, opened with OpenView, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;h.C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;h.N:;C:;h.C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_DocHostSub_RunRow_NewRunsNoPartTrigger()
    // CLAIM: a Document whose own page events have subscribers, opened by Page.Run, then New(), a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;h.C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;h.N:;C:;h.C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure HostNew_Document_ModalEmpty_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by Page.RunModal, New() in the handler, no host stored: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
    begin
        Initialize(false, 0);
        Page.RunModal(Page::"HNE Document");
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('close', '[] hosts=0 lines=0');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('DocumentHandler')]
    procedure HostNew_Document_ModalRow_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by Page.RunModal, New() in the handler, a stored host without lines: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
    begin
        Initialize(true, 0);
        Page.RunModal(Page::"HNE Document");
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('close', '[] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditLines_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host with two lines: the open runs the part's OnAfterGetRecord 4 times and OnAfterGetCurrRecord once; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.R:H1/10000;p.R:H1/20000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] hosts=1 lines=2');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=2');
        Observer.Expect('close', '[] hosts=1 lines=2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewLines_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), a stored host with two lines: the open runs the part's OnAfterGetRecord 4 times and OnAfterGetCurrRecord once; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.R:H1/10000;p.R:H1/20000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] hosts=1 lines=2');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=2');
        Observer.Expect('close', '[] hosts=1 lines=2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_RunLines_NewRunsNoPartTrigger()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), a stored host with two lines: the open runs the part's OnAfterGetRecord 4 times and OnAfterGetCurrRecord once; New() runs OnNewRecord and OnAfterGetCurrRecord of the host and no trigger of the part.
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
        Observer.Expect('open', '[p.O;C:H1;p.R:H1/10000;p.R:H1/20000;p.R:H1/10000;p.R:H1/10000;p.C:H1/10000;] hosts=1 lines=2');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=2');
        Observer.Expect('close', '[] hosts=1 lines=2');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_OpenNewNew_Key_KeyRunsPart6Times()
    // CLAIM: a Document with a linked part, opened with OpenNew, then New(), no host stored, a key typed after New(): the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_TypedNew_Key_KeyRunsPart6Times()
    // CLAIM: a Document with a linked part, opened with OpenNew, a key typed, then New(), no host stored, a key typed after New(): the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=2 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditRow_Key_KeyRunsPart6Times()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host without lines, a key typed after New(): the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=2 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewEmpty_Key_KeyRunsPart2Times()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), no host stored, a key typed after New(): the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each.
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
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewActRow_Key_KeyRunsPart2Times()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), a stored host without lines, a key typed after New(): the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each.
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
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=2 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_RunEmpty_Key_KeyRunsPart6Times()
    // CLAIM: a Document with a linked part, opened by Page.Run, then New(), no host stored, a key typed after New(): the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=1 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_TypedNew_Key_KeyRunsPart6Times()
    // CLAIM: a Card with a linked part, opened with OpenNew, a key typed, then New(), no host stored, a key typed after New(): the open and the typed key run the part's OnNewRecord and OnAfterGetCurrRecord 6 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each.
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
        Observer.Expect('open', '[p.O;N:;C:;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[I:N1;N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('close', '[I:N2;] hosts=2 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_EditRow_Key2_KeyRunsPart6Times()
    // CLAIM: a Document with a linked part, opened with OpenEdit, then New(), a stored host without lines, a key typed after New(), then New() and a key again: the open runs the part's OnNewRecord and OnAfterGetCurrRecord 3 times each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 6 times each, both times.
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
        P.New();
        Observer.Observe('new 2', State());
        P.NoCtl.SetValue('N3');
        Observer.Observe('key 2', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new 2', '[I:N2;N:;C:;] hosts=2 lines=0');
        Observer.Expect('key 2', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=2 lines=0');
        Observer.Expect('close', '[I:N3;] hosts=3 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewRow_Key2_KeyRunsPart2Times()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), a stored host without lines, a key typed after New(), then New() and a key again: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each, both times.
    var
        P: TestPage "HNE Document";
    begin
        Initialize(true, 0);
        P.OpenView();
        Observer.Observe('open', State());
        P.New();
        Observer.Observe('new', State());
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.New();
        Observer.Observe('new 2', State());
        P.NoCtl.SetValue('N3');
        Observer.Observe('key 2', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new 2', '[I:N2;N:;C:;] hosts=2 lines=0');
        Observer.Expect('key 2', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=2 lines=0');
        Observer.Expect('close', '[I:N3;] hosts=3 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewEmpty_Key2_KeyRunsPart2Times()
    // CLAIM: a Document with a linked part, opened with OpenView, then New(), no host stored, a key typed after New(), then New() and a key again: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each, both times.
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
        P.New();
        Observer.Observe('new 2', State());
        P.NoCtl.SetValue('N3');
        Observer.Observe('key 2', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=0 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=0 lines=0');
        Observer.Expect('new 2', '[I:N2;N:;C:;] hosts=1 lines=0');
        Observer.Expect('key 2', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('close', '[I:N3;] hosts=2 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Document_ViewActRow_Key2_KeyRunsPart2Times()
    // CLAIM: a Document with a linked part, opened by the View action of a list, then New(), a stored host without lines, a key typed after New(), then New() and a key again: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each, both times.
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
        P.New();
        Observer.Observe('new 2', State());
        P.NoCtl.SetValue('N3');
        Observer.Observe('key 2', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new 2', '[I:N2;N:;C:;] hosts=2 lines=0');
        Observer.Expect('key 2', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=2 lines=0');
        Observer.Expect('close', '[I:N3;] hosts=3 lines=0');
        Observer.Verify();
    end;

    [Test]
    procedure HostNew_Card_ViewActRow_Key2_KeyRunsPart2Times()
    // CLAIM: a Card with a linked part, opened by the View action of a list, then New(), a stored host without lines, a key typed after New(), then New() and a key again: the open runs the part's OnNewRecord and OnAfterGetCurrRecord once each; New() runs no trigger of the part; the typed key runs OnNewRecord and OnAfterGetCurrRecord of the part 2 times each, both times.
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
        P.NoCtl.SetValue('N2');
        Observer.Observe('key', State());
        P.New();
        Observer.Observe('new 2', State());
        P.NoCtl.SetValue('N3');
        Observer.Observe('key 2', State());
        P.Close();
        Observer.Observe('close', State());
        Observer.Expect('open', '[p.O;C:H1;p.N:H1/x=;p.C:H1/0;] hosts=1 lines=0');
        Observer.Expect('new', '[N:;C:;] hosts=1 lines=0');
        Observer.Expect('key', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=1 lines=0');
        Observer.Expect('new 2', '[I:N2;N:;C:;] hosts=2 lines=0');
        Observer.Expect('key 2', '[p.N:/x=;p.C:/0;p.N:/x=;p.C:/0;] hosts=2 lines=0');
        Observer.Expect('close', '[I:N3;] hosts=3 lines=0');
        Observer.Verify();
    end;
}
