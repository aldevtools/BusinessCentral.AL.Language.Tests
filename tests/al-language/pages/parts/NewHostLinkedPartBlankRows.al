// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-subpagelink-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); SH Trace (codeunit 53001)
// local object: the host table's triggers, the host pages (type, area of the part) and the part pages are under test.
// Probe (al-runner issue 6924): OpenNew on a host with no stored row, whose one part is linked to the host's key by SubPageLink, while the part
//   table holds rows with the blank link value. Which rows does the part show, and is the new host inserted: at the open, at the first
//   call on the part, or at Close? No value is typed in any cell.
//   PartLineBeforeHostKey.al (QH_BlankRows_*) measures this for a content part of a Document and for Close on a Card. ObjPlrProviderTests.Codeunit.al
//   (NewCard_*_StoredBlankKeyLine) measures a FactBox part of a Card, with a key typed before Close. LinkedPartCallSavesHostEdit.al
//   types a value first. The other host page types are open.
// Cells: the test name is NewHost_Page_Rows_Call.
//   Page: LP = ListPlus, List, Worksheet, Card, Document. Content or FactBox is the area of the part. RO = the part page has Editable,
//     InsertAllowed, ModifyAllowed and DeleteAllowed = false; Trace = RO, and the host page and the part page log their page triggers.
//   Rows: BlankRows = two part rows with the blank link value and one of host A; OtherRow = only the one of host A.
//     The link field is not part of the key of the part table.
//   Call: NoCall (nothing, and the page stays open), CloseOnly, PartValue, PartFirst, PartVisible, HostValue (a host field is read).
// Observed: open = the triggers of OpenNew and the stored hosts; call = the answer, the part row shown after First(), the triggers and the stored
//   hosts; close = the triggers of Close, the stored hosts and the part rows.
// Log: H.I / H.M = OnInsert / OnModify of the host table; O / N / R / C = OnOpenPage / OnNewRecord / OnAfterGetRecord / OnAfterGetCurrRecord of the
//   host page, p.O / p.R / p.C those of the part page.
// Not measured: a typed value, New(), more than one part, a stored host with the blank key, a CardPart, a part page that inserts rows.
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
}

codeunit 84565 "NHP Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "SH Trace";
        Observer: Codeunit "Probe Observer";

    local procedure Initialize(BlankRows: Boolean)
    var
        Host: Record "NHP Host";
        Line: Record "NHP Line";
    begin
        Host.DeleteAll();
        Line.DeleteAll();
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

    local procedure CellWorksheetFactBoxRO(CallName: Text)
    var
        P: TestPage "NHP WorksheetFactBoxRO";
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

    [Test]
    procedure NewHost_LPContent_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPContent('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBox('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(false);
        CellLPFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(false);
        CellLPFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(false);
        CellLPFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_NoCall()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartFirst()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartVisible()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_HostValue()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellLPFactBoxTrace('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellListFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellWorksheetFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellCardFactBoxRO('HostValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_NoCall()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('NoCall');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_CloseOnly()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('CloseOnly');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartValue()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('PartValue');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartFirst()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('PartFirst');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartVisible()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('PartVisible');
        Observer.Finish();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_HostValue()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The part row shown, the triggers and the stored hosts.
    begin
        Initialize(true);
        CellDocumentFactBoxRO('HostValue');
        Observer.Finish();
    end;
}
