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
//     Suite = RO, in the shape of a partner page: OnOpenPage of both pages sets CurrPage.Editable to true; the host has RefreshOnActivate, nested groups,
//     a key control with OnValidate and OnAssistEdit, an action and the hidden system parts Links and Notes; the part has CardPageId and SaveValues = false.
//   Rows: BlankRows = two part rows with the blank link value and one of host A; OtherRow = only the one of host A;
//     StoredHost = the rows of BlankRows, and host A is stored.
//     The link field is not part of the key of the part table.
//   Call: NoCall (nothing, and the page stays open), CloseOnly, PartValue, PartFirst, PartVisible, HostValue (a host field is read).
//   A Worksheet cannot be opened with OpenNew, so it has one test: NewHost_WorksheetFactBoxRO_BlankRows_OpenNew.
//   The end of the name says whether the new host is stored after the call (after the open for NoCall).
// Results, the same on 27.5, 28.5 and 29.0: the part shows the rows with the blank link value. With only a row of another host, First() answers No.
//   OpenNew and Close insert no host. The first call on a part in the content area does (Value, First, Visible): OnInsertRecord of the page,
//   then OnInsert of the table, with a blank key. That holds on ListPlus, List, Card and Document, for an editable part, and on
//   ListPlus also for a read-only one and with another host stored. A call on a part in the FactBox area, or on a field of the host, inserts none.
//   The five LPFactBoxSuite cells have the values of LPFactBoxRO.
// Observed: open = the triggers of OpenNew and the stored hosts; call = the answer, the part row shown after First(), the triggers and the stored
//   hosts; close = the triggers of Close, the stored hosts and the part rows.
// Log: H.I / H.M = OnInsert / OnModify of the host table; N / I = OnNewRecord / OnInsertRecord of the host page (all hosts but LPFactBox,
//   LPFactBoxRO and LPFactBoxSuite); O / R / C = its OnOpenPage / OnAfterGetRecord / OnAfterGetCurrRecord (LPFactBoxTrace only);
//   p.O / p.R / p.C = OnOpenPage / OnAfterGetRecord / OnAfterGetCurrRecord of the part page (LPFactBoxTrace only).
// Not measured: a typed value, New(), more than one part, a stored host with the blank key, a CardPart, a part page that inserts rows, Editable() of
//   the part, a NavigatePage or StandardDialog host, a read-only content part on another page type than ListPlus,
//   Visible() of the part of LPFactBoxSuite.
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

page 84567 "NHP Lines Suite"
{
    PageType = ListPart;
    SourceTable = "NHP Line";
    UsageCategory = None;
    CardPageId = "NHP CardContent";
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    SaveValues = false;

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
        CurrPage.Editable := true;
    end;
}

page 84566 "NHP LPFactBoxSuite"
{
    PageType = ListPlus;
    SourceTable = "NHP Host";
    UsageCategory = None;
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            group(General)
            {
                group(LeftColumn)
                {
                    ShowCaption = false;
                    field(NoCtl; Rec."No.")
                    {
                        ApplicationArea = All;
                        Importance = Promoted;
                        ShowMandatory = true;

                        trigger OnAssistEdit()
                        begin
                            CurrPage.Update();
                        end;

                        trigger OnValidate()
                        begin
                            CurrPage.Update();
                        end;
                    }
                    field(NameCtl; Rec.Name) { ApplicationArea = All; }
                }
                group(RightColumn)
                {
                    ShowCaption = false;
                    field(CreatedByCtl; Rec.SystemCreatedBy)
                    {
                        ApplicationArea = All;
                        Visible = false;
                    }
                    field(CreatedAtCtl; Rec.SystemCreatedAt)
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                }
            }
        }
        area(FactBoxes)
        {
            part(Lines; "NHP Lines Suite")
            {
                ApplicationArea = All;
                Caption = 'Lines';
                SubPageLink = "Host No." = field("No.");
            }
            systempart(LinksPart; Links)
            {
                ApplicationArea = RecordLinks;
                Visible = false;
            }
            systempart(NotesPart; Notes)
            {
                ApplicationArea = Notes;
                Visible = false;
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CountHosts)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Message('%1', Rec.Count());
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        CurrPage.Editable := true;
    end;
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

    local procedure CellLPFactBoxSuite(CallName: Text)
    var
        P: TestPage "NHP LPFactBoxSuite";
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
    procedure NewHost_LPContent_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContent('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContent('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartValue_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContent('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartFirst_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContent('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_PartVisible_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContent('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContent('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_StoredHost_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value and another host are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, true);
        CellLPContent('CloseOnly');
        Observer.Expect('open', '[N;] hosts=1');
        Observer.Expect('call', ' [] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContent_StoredHost_PartValue_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, while rows with the blank link value and another host are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, true);
        CellLPContent('PartValue');
        Observer.Expect('open', '[N;] hosts=1');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=2');
        Observer.Expect('close', '[] hosts=2 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('NoCall');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('CloseOnly');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('PartValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('PartFirst');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('PartVisible');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBox_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBox('HostValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('NoCall');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('CloseOnly');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartFirst');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('PartVisible');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxRO('HostValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('CloseOnly');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: a part field is read, then Close. The part shows no row, and the new host is not inserted.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('PartValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_OtherRow_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while only a row of another host is stored: First() of the part, then Close. The part shows no row, and the new host is not inserted.
    begin
        Initialize(false, false);
        CellLPFactBoxRO('PartFirst');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'N, [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_StoredHost_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value and another host are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, true);
        CellLPFactBoxRO('CloseOnly');
        Observer.Expect('open', '[] hosts=1');
        Observer.Expect('call', ' [] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxRO_StoredHost_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, while rows with the blank link value and another host are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, true);
        CellLPFactBoxRO('PartValue');
        Observer.Expect('open', '[] hosts=1');
        Observer.Expect('call', 'B1 [] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('NoCall');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('CloseOnly');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartValue');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartFirst');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('PartVisible');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxTrace_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, with page triggers, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxTrace('HostValue');
        Observer.Expect('open', '[O;p.O;N;C:;p.R:B1;p.R:B2;p.R:B1;p.R:B1;p.C:B1;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListFactBoxRO_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListFactBoxRO('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_WorksheetFactBoxRO_BlankRows_OpenNew_Raises()
    // CLAIM: OpenNew on a Worksheet with a linked FactBox part, read-only, while rows with the blank link value are stored: it raises, no new-record or insert trigger runs (the others are not logged) and no host is stored.
    var
        P: TestPage "NHP WorksheetFactBoxRO";
    begin
        Initialize(true, false);
        asserterror P.OpenNew();
        Observer.Observe('error', GetLastErrorText());
        Observer.Observe('open', State());
        Observer.Expect('error', 'The view mode ''Create'' is not supported by the page ID ''84558''.');
        Observer.Expect('open', '[] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardFactBoxRO_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardFactBoxRO('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_PartVisible_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentFactBoxRO_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked FactBox part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentFactBoxRO('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContentRO('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContentRO('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartValue_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContentRO('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartFirst_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContentRO('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_PartVisible_HostInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: Visible() of the part, then Close. The call inserts the new host.
    begin
        Initialize(true, false);
        CellLPContentRO('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPContentRO_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked content part, read-only, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPContentRO('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListContent('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListContent('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartValue_HostInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellListContent('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartFirst_HostInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellListContent('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_PartVisible_HostInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The call inserts the new host.
    begin
        Initialize(true, false);
        CellListContent('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_ListContent_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a List with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellListContent('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardContent('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardContent('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartValue_HostInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellCardContent('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartFirst_HostInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellCardContent('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_PartVisible_HostInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The call inserts the new host.
    begin
        Initialize(true, false);
        CellCardContent('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_CardContent_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a Card with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellCardContent('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentContent('NoCall');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentContent('CloseOnly');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartValue_HostInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellDocumentContent('PartValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartFirst_HostInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the call inserts the new host.
    begin
        Initialize(true, false);
        CellDocumentContent('PartFirst');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y,B1 [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_PartVisible_HostInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: Visible() of the part, then Close. The call inserts the new host.
    begin
        Initialize(true, false);
        CellDocumentContent('PartVisible');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', 'Y [I;H.I:;] hosts=1');
        Observer.Expect('close', '[] hosts=1 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_DocumentContent_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a Document with a linked content part, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellDocumentContent('HostValue');
        Observer.Expect('open', '[N;] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxSuite_BlankRows_NoCall_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, in the shape of a partner page, while rows with the blank link value are stored: no call on the part and no Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxSuite('NoCall');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxSuite_BlankRows_CloseOnly_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, in the shape of a partner page, while rows with the blank link value are stored: no call on the part, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxSuite('CloseOnly');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxSuite_BlankRows_PartValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, in the shape of a partner page, while rows with the blank link value are stored: a part field is read, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxSuite('PartValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxSuite_BlankRows_PartFirst_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, in the shape of a partner page, while rows with the blank link value are stored: First() of the part, then Close. The part shows row B1, and the new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxSuite('PartFirst');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', 'Y,B1 [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;

    [Test]
    procedure NewHost_LPFactBoxSuite_BlankRows_HostValue_HostNotInserted()
    // CLAIM: OpenNew on a ListPlus with a linked FactBox part, read-only, in the shape of a partner page, while rows with the blank link value are stored: a host field is read, then Close. The new host is not inserted.
    begin
        Initialize(true, false);
        CellLPFactBoxSuite('HostValue');
        Observer.Expect('open', '[] hosts=0');
        Observer.Expect('call', ' [] hosts=0');
        Observer.Expect('close', '[] hosts=0 lines=A1/A,B1/,B2/,');
        Observer.Verify();
    end;
}
