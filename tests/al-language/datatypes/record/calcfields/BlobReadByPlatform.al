// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-calcfields-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160); own tables 73781 and 73782, report 73780, page 73780, xmlport 73780, codeunits 73788 and 73789
// Probe (AL Runner issue 11072): a temporary row holds a Blob and the PLATFORM reads it, without CalcFields: a report's dataitem loop, a
//   page's navigation, an XMLport's export. Does the Blob travel with C := Rec and C.Insert() under a new key (form "copy"), or with Rec
//   itself given a new key and inserted (form "rekey")? The reads by AL record methods are measured by corpus PR 2436.
// Rows: T1 ('hello-1'), T2 ('hello-2'), T3 ('hello-3'), inserted through a second variable that shares the temporary table
//   (Copy(.., true)), so the record the platform reads into never held the content.
// Reading: "read" = the key of the row the platform had read; "copy" = the Blob of the inserted record after its CalcFields(Body).
// Cells:
//   Report_*: a temporary dataitem; OnAfterGetRecord of the first and of a later row, and OnPostDataItem.
//   Page_*: a page with SourceTableTemporary driven by a TestPage; a page action on the row it opens on and after Next, Previous and Last.
//   XmlPort_*: an export with a temporary table element; the row trigger for the first and a later row, and OnPostXmlPort.
//   *_CopyStreamOver_*: CopyStream of 'XYZ' into a new OutStream of the longer Blob, then Modify and CalcFields (AL Runner pull request 11537).
//   *_CalcFields_*_Control: the same with CalcFields on the source before the copy.
//   Record_*_Control: a plain FindSet, and FindSet with Next, as corpus PR 2436 measures them.
//   SharedTable_*: A reads a row (Get, FindSet); B, sharing the temporary table, writes another Blob and Modifies; A changes another field
//   and Modifies the same key. Which Blob does the row hold?
// MEASURED by the CI run of corpus PR 2451, the same on BC 27.5, 28.5 and 29.0: the 27 cells of that pull request as written here. The platform reads answer as
//   the reads by AL record methods do (no content travels), and in the SharedTable cells B's content stays.
// The *_CopyStreamOver_* cells were measured later, on a local BC 28.5 in a standalone app; the CI checks the other versions.
// That run measured the file before its tests were named by their outcome and before Initialize; nothing observed changed.
// BC versions: 27, 28, 29

// local object: the temporary rows.
table 73781 "LT PFR Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Note; Text[30]) { }
        field(3; Body; Blob) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

// local object: what the triggers of the report, page and xmlport read.
table 73782 "LT PFR Log"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Name; Code[20]) { }
        field(2; Value; Text[100]) { }
    }

    keys
    {
        key(PK; Name) { Clustered = true; }
    }
}

// local object: the seeding and the two forms, shared by every host.
codeunit 73788 "LT PFR Probe"
{
    // T1, T2, T3 through a second variable on the same temporary table: Rec never holds what was written.
    procedure Seed(var Rec: Record "LT PFR Row" temporary)
    var
        Writer: Record "LT PFR Row" temporary;
        i: Integer;
    begin
        Writer.Copy(Rec, true);
        Writer.Reset();
        Writer.DeleteAll();
        for i := 1 to 3 do begin
            Clear(Writer.Body);
            Writer.Init();
            Writer."No." := 'T' + Format(i);
            Write(Writer, 'hello-' + Format(i));
            Writer.Insert();
        end;
    end;

    procedure Write(var Rec: Record "LT PFR Row" temporary; Content: Text)
    var
        OutS: OutStream;
    begin
        Rec.Body.CreateOutStream(OutS);
        OutS.WriteText(Content);
    end;

    // C := Rec, a new key, C.Insert(), C.CalcFields(Body).
    procedure CopyInsert(var Rec: Record "LT PFR Row" temporary)
    var
        C: Record "LT PFR Row" temporary;
    begin
        Log('read', Rec."No.");
        C := Rec;
        C."No." := CopyStr(Rec."No." + 'A', 1, 20);
        C.Insert();
        C.CalcFields(Body);
        Log('copy', Show(C));
    end;

    // Rec itself: a new key, Insert, CalcFields(Body). The new key sorts right after the old one, so a loop goes on with the next row.
    procedure RekeyInsert(var Rec: Record "LT PFR Row" temporary)
    begin
        Log('read', Rec."No.");
        Rec."No." := CopyStr(Rec."No." + 'A', 1, 20);
        Rec.Insert();
        Rec.CalcFields(Body);
        Log('copy', Show(Rec));
    end;

    // CopyStream of 'XYZ' into a new OutStream of the longer Blob the platform read without CalcFields.
    procedure CopyOver(var Rec: Record "LT PFR Row" temporary)
    var
        Source: Record "LT PFR Row" temporary;
        OutS: OutStream;
        InS: InStream;
    begin
        Log('read', Rec."No.");
        Write(Source, 'XYZ');
        Source.Body.CreateInStream(InS);
        Rec.Body.CreateOutStream(OutS);
        CopyStream(OutS, InS);
        Log('copy', Show(Rec));
        Rec.Modify();
        Rec.CalcFields(Body);
        Log('stored', Show(Rec));
    end;

    procedure Show(var Rec: Record "LT PFR Row" temporary): Text
    var
        InS: InStream;
        Content: Text;
    begin
        if Rec.Body.HasValue() then begin
            Rec.Body.CreateInStream(InS);
            InS.ReadText(Content);
        end;
        exit(StrSubstNo('hasValue=%1 text=[%2]', Rec.Body.HasValue(), Content));
    end;

    procedure Log(Name: Code[20]; Value: Text)
    var
        Entry: Record "LT PFR Log";
    begin
        Entry.Name := Name;
        Entry.Value := CopyStr(Value, 1, 100);
        Entry.Insert();
    end;
}

// local object: the temporary dataitem. Mode says where the copy is made and in which form.
report 73780 "LT PFR Report"
{
    ProcessingOnly = true;
    UseRequestPage = false;

    dataset
    {
        dataitem(Item; "LT PFR Row")
        {
            UseTemporary = true;

            trigger OnPreDataItem()
            begin
                Probe.Seed(Item);
            end;

            trigger OnAfterGetRecord()
            begin
                Visited += 1;
                case true of
                    (Mode = 'first-copy') and (Visited = 1), (Mode = 'later-copy') and (Visited = 2):
                        Probe.CopyInsert(Item);
                    (Mode = 'first-rekey') and (Visited = 1), (Mode = 'later-rekey') and (Visited = 2):
                        Probe.RekeyInsert(Item);
                    (Mode = 'first-over') and (Visited = 1), (Mode = 'later-over') and (Visited = 2):
                        Probe.CopyOver(Item);
                    (Mode = 'first-calcfields') and (Visited = 1):
                        begin
                            Item.CalcFields(Body);
                            Probe.CopyInsert(Item);
                        end;
                end;
            end;

            trigger OnPostDataItem()
            begin
                case Mode of
                    'post-copy':
                        Probe.CopyInsert(Item);
                    'post-rekey':
                        Probe.RekeyInsert(Item);
                    'post-over':
                        Probe.CopyOver(Item);
                end;
            end;
        }
    }

    var
        Probe: Codeunit "LT PFR Probe";
        Mode: Text;
        Visited: Integer;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
}

// local object: the page over a temporary source table.
page 73780 "LT PFR Page"
{
    PageType = List;
    SourceTable = "LT PFR Row";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CopyRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Probe.CopyInsert(Rec);
                end;
            }
            action(RekeyRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Probe.RekeyInsert(Rec);
                end;
            }
            action(CopyOverRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Probe.CopyOver(Rec);
                end;
            }
            action(CalcThenCopyRow)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec.CalcFields(Body);
                    Probe.CopyInsert(Rec);
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Probe.Seed(Rec);
    end;

    var
        Probe: Codeunit "LT PFR Probe";
}

// local object: the export with a temporary table element. Mode says where the copy is made and in which form.
xmlport 73780 "LT PFR Export"
{
    Direction = Export;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Item; "LT PFR Row")
            {
                UseTemporary = true;
                fieldelement(No; Item."No.") { }

                trigger OnPreXmlItem()
                begin
                    Probe.Seed(Item);
                end;

                trigger OnAfterGetRecord()
                begin
                    Visited += 1;
                    case true of
                        (Mode = 'first-copy') and (Visited = 1), (Mode = 'later-copy') and (Visited = 2):
                            Probe.CopyInsert(Item);
                        (Mode = 'first-rekey') and (Visited = 1), (Mode = 'later-rekey') and (Visited = 2):
                            Probe.RekeyInsert(Item);
                        (Mode = 'first-over') and (Visited = 1), (Mode = 'later-over') and (Visited = 2):
                            Probe.CopyOver(Item);
                        (Mode = 'first-calcfields') and (Visited = 1):
                            begin
                                Item.CalcFields(Body);
                                Probe.CopyInsert(Item);
                            end;
                    end;
                end;
            }
        }
    }

    trigger OnPostXmlPort()
    begin
        case Mode of
            'after-copy':
                Probe.CopyInsert(Item);
            'after-rekey':
                Probe.RekeyInsert(Item);
            'after-over':
                Probe.CopyOver(Item);
        end;
    end;

    var
        Probe: Codeunit "LT PFR Probe";
        Mode: Text;
        Visited: Integer;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;
}

codeunit 73789 "LT PFR Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Report_First_Copy_NoContent()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the first row: after C := Rec and C.Insert(), the inserted record holds no
    // content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('first-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_First_Rekey_NoContent()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the first row: after Rec given a new key and inserted, the inserted record holds
    // no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('first-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Later_Copy_NoContent()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the second row: after C := Rec and C.Insert(), the inserted record holds no
    // content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('later-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Later_Rekey_NoContent()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the second row: after Rec given a new key and inserted, the inserted record holds
    // no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('later-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Post_Copy_NoContent()
    // CLAIM: in a temporary dataitem, OnPostDataItem: after C := Rec and C.Insert(), the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('post-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Post_Rekey_NoContent()
    // CLAIM: in a temporary dataitem, OnPostDataItem: after Rec given a new key and inserted, the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('post-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_First_CalcFields_KeepsContent_Control()
    // CLAIM: in a temporary dataitem, with CalcFields on the source first, C := Rec and C.Insert() keeps the content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('first-calcfields');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[hello-1]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Open_Copy_NoContent()
    // CLAIM: on a page with a temporary source table, on the row the page opens on: after C := Rec and C.Insert(), the inserted record
    // holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.CopyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Open_Rekey_NoContent()
    // CLAIM: on a page with a temporary source table, on the row the page opens on: after Rec given a new key and inserted, the inserted
    // record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.RekeyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Next_Copy_NoContent()
    // CLAIM: on a page with a temporary source table, after Next: after C := Rec and C.Insert(), the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Next();
        Card.CopyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Next_Rekey_NoContent()
    // CLAIM: on a page with a temporary source table, after Next: after Rec given a new key and inserted, the inserted record holds no
    // content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Next();
        Card.RekeyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Previous_Copy_NoContent()
    // CLAIM: on a page with a temporary source table, after Next, Next and Previous: after C := Rec and C.Insert(), the inserted record
    // holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Next();
        Card.Next();
        Card.Previous();
        Card.CopyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Previous_Rekey_NoContent()
    // CLAIM: on a page with a temporary source table, after Next, Next and Previous: after Rec given a new key and inserted, the inserted
    // record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Next();
        Card.Next();
        Card.Previous();
        Card.RekeyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Last_Copy_NoContent()
    // CLAIM: on a page with a temporary source table, after Last: after C := Rec and C.Insert(), the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Last();
        Card.CopyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Last_Rekey_NoContent()
    // CLAIM: on a page with a temporary source table, after Last: after Rec given a new key and inserted, the inserted record holds no
    // content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Last();
        Card.RekeyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Open_CalcFields_KeepsContent_Control()
    // CLAIM: on a page with a temporary source table, with CalcFields on Rec first, C := Rec and C.Insert() keeps the content.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.CalcThenCopyRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[hello-1]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_First_Copy_NoContent()
    // CLAIM: in an export with a temporary table element, the row trigger of the first row: after C := Rec and C.Insert(), the inserted
    // record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('first-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_First_Rekey_NoContent()
    // CLAIM: in an export with a temporary table element, the row trigger of the first row: after Rec given a new key and inserted, the
    // inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('first-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Later_Copy_NoContent()
    // CLAIM: in an export with a temporary table element, the row trigger of the second row: after C := Rec and C.Insert(), the inserted
    // record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('later-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Later_Rekey_NoContent()
    // CLAIM: in an export with a temporary table element, the row trigger of the second row: after Rec given a new key and inserted, the
    // inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('later-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_After_Copy_NoContent()
    // CLAIM: in an export with a temporary table element, OnPostXmlPort: after C := Rec and C.Insert(), the inserted record holds no
    // content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('after-copy');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_After_Rekey_NoContent()
    // CLAIM: in an export with a temporary table element, OnPostXmlPort: after Rec given a new key and inserted, the inserted record holds
    // no content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('after-rekey');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_First_CalcFields_KeepsContent_Control()
    // CLAIM: in an export with a temporary table element, with CalcFields on the source first, C := Rec and C.Insert() keeps the content.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('first-calcfields');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[hello-1]');
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSet_NoContent_Control()
    // CLAIM: after an AL FindSet, C := S and C.Insert(): the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT PFR Row" temporary;
        Probe: Codeunit "LT PFR Probe";
    begin
        Initialize();
        Probe.Seed(S);
        S.FindSet();
        Probe.CopyInsert(S);
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure Record_FindSetNext_NoContent_Control()
    // CLAIM: after an AL FindSet and Next, C := S and C.Insert(): the inserted record holds no content.
    var
        Observer: Codeunit "Probe Observer";
        S: Record "LT PFR Row" temporary;
        Probe: Codeunit "LT PFR Probe";
    begin
        Initialize();
        Probe.Seed(S);
        S.FindSet();
        S.Next();
        Probe.CopyInsert(S);
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=No text=[]');
        Observer.Verify();
    end;

    [Test]
    procedure SharedTable_Get_StaleModify_KeepsOtherContent()
    // CLAIM: A reads T1 by Get, B (sharing the table) writes other content and Modifies, then A changes Note and Modifies: the row holds
    // B's content and A's Note.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT PFR Row" temporary;
        B: Record "LT PFR Row" temporary;
        Stored: Record "LT PFR Row" temporary;
        Probe: Codeunit "LT PFR Probe";
    begin
        Initialize();
        Probe.Seed(A);
        A.Get('T1');
        B.Copy(A, true);
        B.Get('T1');
        Clear(B.Body);
        Probe.Write(B, 'changed');
        B.Modify();
        A.Note := 'by A';
        A.Modify();
        Stored.Copy(A, true);
        Stored.Get('T1');
        Stored.CalcFields(Body);
        Observer.Observe('note', Stored.Note);
        Observer.Observe('stored', Probe.Show(Stored));
        Observer.Expect('note', 'by A');
        Observer.Expect('stored', 'hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    [Test]
    procedure SharedTable_FindSet_StaleModify_KeepsOtherContent()
    // CLAIM: A reads T1 by FindSet, B (sharing the table) writes other content and Modifies, then A changes Note and Modifies: the row
    // holds B's content and A's Note.
    var
        Observer: Codeunit "Probe Observer";
        A: Record "LT PFR Row" temporary;
        B: Record "LT PFR Row" temporary;
        Stored: Record "LT PFR Row" temporary;
        Probe: Codeunit "LT PFR Probe";
    begin
        Initialize();
        Probe.Seed(A);
        A.FindSet();
        B.Copy(A, true);
        B.Get('T1');
        Clear(B.Body);
        Probe.Write(B, 'changed');
        B.Modify();
        A.Note := 'by A';
        A.Modify();
        Stored.Copy(A, true);
        Stored.Get('T1');
        Stored.CalcFields(Body);
        Observer.Observe('note', Stored.Note);
        Observer.Observe('stored', Probe.Show(Stored));
        Observer.Expect('note', 'by A');
        Observer.Expect('stored', 'hasValue=Yes text=[changed]');
        Observer.Verify();
    end;

    // Every test starts here: the log of the triggers is empty. The rows are temporary, so nothing else is left over.
    local procedure Initialize()
    var
        Entry: Record "LT PFR Log";
    begin
        Entry.DeleteAll();
    end;

    local procedure ObserveLog(var Observer: Codeunit "Probe Observer")
    var
        Entry: Record "LT PFR Log";
    begin
        if Entry.Get('READ') then
            Observer.Observe('read', Entry.Value)
        else
            Observer.Observe('read', '<no trigger>');
        if Entry.Get('COPY') then
            Observer.Observe('copy', Entry.Value)
        else
            Observer.Observe('copy', '<no trigger>');
        if Entry.Get('STORED') then
            Observer.Observe('stored', Entry.Value);
    end;

    local procedure RunReport(Mode: Text)
    var
        BprReport: Report "LT PFR Report";
    begin
        BprReport.SetMode(Mode);
        BprReport.UseRequestPage(false);
        BprReport.Run();
    end;

    local procedure RunExport(Mode: Text)
    var
        Target: Record "LT PFR Row" temporary;
        Export: XmlPort "LT PFR Export";
        OutS: OutStream;
    begin
        Target.Body.CreateOutStream(OutS);
        Export.SetMode(Mode);
        Export.SetDestination(OutS);
        Export.Export();
    end;

    [Test]
    procedure Report_First_CopyStreamOver_Cuts()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the first row:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('first-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Later_CopyStreamOver_Cuts()
    // CLAIM: in a temporary dataitem, OnAfterGetRecord of the second row:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('later-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure Report_Post_CopyStreamOver_Cuts()
    // CLAIM: in a temporary dataitem, OnPostDataItem:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunReport('post-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_First_CopyStreamOver_Cuts()
    // CLAIM: in an export with a temporary table element, the row trigger of the first row:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('first-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_Later_CopyStreamOver_Cuts()
    // CLAIM: in an export with a temporary table element, the row trigger of the second row:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('later-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure XmlPort_After_CopyStreamOver_Cuts()
    // CLAIM: in an export with a temporary table element, OnPostXmlPort:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
    begin
        Initialize();
        RunExport('after-over');
        ObserveLog(Observer);
        Observer.Expect('read', 'T3');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Open_CopyStreamOver_Cuts()
    // CLAIM: in a page with a temporary source table, the row the page opens on:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.CopyOverRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T1');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;

    [Test]
    procedure Page_Next_CopyStreamOver_Cuts()
    // CLAIM: in a page with a temporary source table, after Next:
    // CopyStream of 'XYZ' over the longer Blob leaves 'XYZ', in the record and in the row.
    var
        Observer: Codeunit "Probe Observer";
        Card: TestPage "LT PFR Page";
    begin
        Initialize();
        Card.OpenView();
        Card.Next();
        Card.CopyOverRow.Invoke();
        Card.Close();
        ObserveLog(Observer);
        Observer.Expect('read', 'T2');
        Observer.Expect('copy', 'hasValue=Yes text=[XYZ]');
        Observer.Expect('stored', 'hasValue=Yes text=[XYZ]');
        Observer.Verify();
    end;
}
