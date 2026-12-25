// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001)
// local object: the host table's triggers, the host pages (type, area of the part) and the part pages are under test.
// Probe (al-runner issue 6924): OpenNew on a host whose one part is linked to the host's key by SubPageLink, while the part
//   table holds rows with the blank link value. Which rows does the part show, and is the new host inserted: at the open, at the first
//   call on the part, or at Close? Does the area of the part, the page type or the editable part page decide that? No value is typed in any cell.
//   PartLineBeforeHostKey.al (QH_BlankRows_*) measures this for a content part of a Document and for Close on a Card. ObjPlrProviderTests.Codeunit.al
//   (NewCard_*_StoredBlankKeyLine) measures a FactBox part of a Card, with a key typed before Close. LinkedPartCallSavesHostEdit.al
//   types a value first. The other host page types are open.
// Cells: the test name is NewHost_Page_Rows_Call.
//   Page: LP = ListPlus, List, Worksheet, Card, Document. Content or FactBox is the area of the part. RO = the part page has Editable,
//     InsertAllowed, ModifyAllowed and DeleteAllowed = false; without RO it can be edited. Trace = RO, and the part page logs its page triggers.
//   Rows: BlankRows = two part rows with the blank link value and one of host A; OtherRow = only the one of host A;
//     StoredHost = the rows of BlankRows, and host A is stored.
//     The link field is not part of the key of the part table.
//   Call: NoCall (nothing, and the page stays open), CloseOnly, PartValue, PartFirst, PartVisible, HostValue (a host field is read).
//   A Worksheet cannot be opened with OpenNew, so it has one test: NewHost_WorksheetFactBoxRO_BlankRows_OpenNew.
// Observed: open = the triggers of OpenNew and the stored hosts; call = the answer, the part row shown after First(), the triggers and the stored
//   hosts; close = the triggers of Close, the stored hosts and the part rows.
// Log: H.I / H.M = OnInsert / OnModify of the host table; N / I = OnNewRecord / OnInsertRecord of the host page (all hosts but LPFactBox and
//   LPFactBoxRO, which have no page triggers); O / R / C = its OnOpenPage / OnAfterGetRecord / OnAfterGetCurrRecord (LPFactBoxTrace only);
//   p.O / p.R / p.C = OnOpenPage / OnAfterGetRecord / OnAfterGetCurrRecord of the part page (LPFactBoxTrace only).
// Not measured: a typed value, New(), more than one part, a stored host with the blank key, a CardPart, a part page that inserts rows, Editable() of
//   the part, a NavigatePage or StandardDialog host, a read-only content part on another page type than ListPlus.
// BC versions: 27.5, 28.5, 29.0

table 84550 "NHP Host"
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
        Log.Add('H.I:' + "No.");
    end;

    trigger OnModify()
    var
        Log: Codeunit "SH Trace";
    begin
        Log.Add('H.M:' + "No.");
    end;
}

table 84551 "NHP Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; "Host No."; Code[20]) { }
    }

    keys
    {
        key(PK; "Code") { Clustered = true; }
    }
}

page 84550 "NHP Lines Edit"
{
    PageType = ListPart;
    SourceTable = "NHP Line";
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 84551 "NHP Lines RO"
{
    PageType = ListPart;
    SourceTable = "NHP Line";
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            }
        }
    }
}

page 84552 "NHP Lines Trace"
{
    PageType = ListPart;
    SourceTable = "NHP Line";
    UsageCategory = None;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(CodeCtl; Rec."Code") { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('p.O');
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('p.R:' + Rec."Code");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('p.C:' + Rec."Code");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84553 "NHP LPContent"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Edit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84554 "NHP LPFactBox"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Edit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
}

page 84555 "NHP LPFactBoxRO"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }
}

page 84556 "NHP LPFactBoxTrace"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Trace") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnOpenPage()
    begin
        Log.Add('O');
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    trigger OnAfterGetRecord()
    begin
        Log.Add('R:' + Rec."No.");
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C:' + Rec."No.");
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84557 "NHP ListFactBoxRO"
{
    PageType = List;
    SourceTable = "NHP Host";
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
        }
        area(FactBoxes)
        {
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84558 "NHP WorksheetFactBoxRO"
{
    PageType = Worksheet;
    SourceTable = "NHP Host";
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
        }
        area(FactBoxes)
        {
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84559 "NHP CardFactBoxRO"
{
    PageType = Card;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84560 "NHP DocumentFactBoxRO"
{
    PageType = Document;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84561 "NHP LPContentRO"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines RO") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84562 "NHP ListContent"
{
    PageType = List;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Edit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84563 "NHP CardContent"
{
    PageType = Card;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Edit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

page 84564 "NHP DocumentContent"
{
    PageType = Document;
    SourceTable = "NHP Host";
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
            part(Lines; "NHP Lines Edit") { ApplicationArea = All; SubPageLink = "Host No." = field("No."); }
        }
    }

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I');
        exit(true);
    end;

    var
        Log: Codeunit "SH Trace";
}

codeunit 84565 "NHP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(BlankRows: Boolean; StoredHost: Boolean)
    var
        Host: Record "NHP Host";
        Line: Record "NHP Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
        if StoredHost then begin
            Host."No." := 'A';
            Host.Insert();
        end;
        AddLine('A1', 'A');
        if BlankRows then begin
            AddLine('B1', '');
            AddLine('B2', '');
        end;
        Log.Reset();
        Clear(Observer);
    end;

    local procedure AddLine(LineCode: Code[10]; HostNo: Code[20])
    var
        Line: Record "NHP Line";
    begin
        Line.Init();
        Line."Code" := LineCode;
        Line."Host No." := HostNo;
        Line.Insert();
    end;

    local procedure State() Result: Text
    var
        Host: Record "NHP Host";
    begin
        Result := '[' + Log.Take() + '] hosts=' + Format(Host.Count());
    end;

    local procedure Lines() Result: Text
    var
        Line: Record "NHP Line";
    begin
        Result := ' lines=';
        if Line.FindSet() then
            repeat
                Result += Line."Code" + '/' + Line."Host No." + ',';
            until Line.Next() = 0;
    end;

    local procedure YN(Value: Boolean): Text
    begin
        if Value then
            exit('Y');
        exit('N');
    end;

    local procedure CellLPContent(CallName: Text)
    var
        P: TestPage "NHP LPContent";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellLPFactBox(CallName: Text)
    var
        P: TestPage "NHP LPFactBox";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellLPFactBoxRO(CallName: Text)
    var
        P: TestPage "NHP LPFactBoxRO";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellLPFactBoxTrace(CallName: Text)
    var
        P: TestPage "NHP LPFactBoxTrace";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellListFactBoxRO(CallName: Text)
    var
        P: TestPage "NHP ListFactBoxRO";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellCardFactBoxRO(CallName: Text)
    var
        P: TestPage "NHP CardFactBoxRO";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellDocumentFactBoxRO(CallName: Text)
    var
        P: TestPage "NHP DocumentFactBoxRO";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellLPContentRO(CallName: Text)
    var
        P: TestPage "NHP LPContentRO";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellListContent(CallName: Text)
    var
        P: TestPage "NHP ListContent";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellCardContent(CallName: Text)
    var
        P: TestPage "NHP CardContent";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    local procedure CellDocumentContent(CallName: Text)
    var
        P: TestPage "NHP DocumentContent";
        Answer: Text;
    begin
        P.OpenNew();
        Observer.Observe('open', State());
        case CallName of
            'PartValue':
                Answer := P.Lines.CodeCtl.Value();
            'PartFirst':
                begin
                    Answer := YN(P.Lines.First());
                    Answer += ',' + P.Lines.CodeCtl.Value();
                end;
            'PartVisible':
                Answer := YN(P.Lines.Visible());
            'HostValue':
                Answer := P.NoCtl.Value();
        end;
        Observer.Observe('call', Answer + ' ' + State());
        if CallName = 'NoCall' then
            exit;
        P.Close();
        Observer.Observe('close', State() + Lines());
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContent('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_StoredHost_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value and another host are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, true);
        CellLPContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_StoredHost_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value and another host are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, true);
        CellLPContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBox('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_StoredHost_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value and another host are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, true);
        CellLPFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_StoredHost_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value and another host are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, true);
        CellLPFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part and no Close. The rows the part reads, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part, then Close. The rows the part reads, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: Visible() of the part, then Close. The rows the part reads, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a host field is read, then Close. The rows the part reads, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_OpenNew()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: the error, the triggers and the stored hosts.
    var
        P: TestPage "NHP WorksheetFactBoxRO";
    begin
        Initialize(true, false);
        asserterror P.OpenNew();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('open', State());
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellLPContentRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_NoCall()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartValue()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartFirst()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartVisible()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_HostValue()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellListContent('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_NoCall()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartValue()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_HostValue()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellCardContent('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_NoCall()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartValue()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_HostValue()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The triggers and the stored hosts.
    begin
        Initialize(true, false);
        CellDocumentContent('HostValue');
        Observer.Finish();
    end;
}
