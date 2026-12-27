// SetValue on a variable control of a new record: page types, control positions, triggers and record states. The trace
// is NEW (page OnNewRecord), INS (page OnInsertRecord), T-I and T-M (table triggers) and V (the control's validation,
// with whether a header could be read by the page's key and the number of stored headers at that moment).
// Measured on BC 27.5, 28.5 and 29.0 (identical). The expected values are the measured text of the standalone probe
// app. The two Worksheet tests assert the error that BC raised at OpenNew, in an asserterror form.
// Scope: in-scope (Cloud-compatible)
// Fixtures used: the tables and pages of this file. More cells of the same fixtures: OnhOpenModeTests.al.

table 78427 "ONH Log Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Marker; Code[20]) { }
        field(3; Payload; Text[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "ONH Log";
    begin
        Log.Add('T-I');
        if "No." = '' then
            "No." := 'DOC-01';
    end;

    trigger OnModify()
    var
        Log: Codeunit "ONH Log";
    begin
        Log.Add('T-M');
    end;
}

table 78428 "ONH Err Row"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Marker; Code[20]) { }
        field(3; Payload; Text[20]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }

    trigger OnInsert()
    var
        Log: Codeunit "ONH Log";
    begin
        Log.Add('T-I');
        Error('ONH insert refused');
    end;
}

page 78480 "ONH Log Doc"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78481 "ONH Log Doc Harmless"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Look(Rec); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78482 "ONH Log Doc NoTrigger"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78483 "ONH Log Doc First"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78484 "ONH Log Card"
{
    PageType = Card;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78485 "ONH Log ListPlus"
{
    PageType = ListPlus;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78486 "ONH Log Worksheet"
{
    PageType = Worksheet;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78487 "ONH Log Worksheet Top"
{
    PageType = Worksheet;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78488 "ONH Log List"
{
    PageType = List;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78489 "ONH Log List Top"
{
    PageType = List;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(Header)
            {
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78490 "ONH Log CardPart"
{
    PageType = CardPart;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78491 "ONH Log ListPart"
{
    PageType = ListPart;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78492 "ONH Log Doc InsFalse"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, ScanInput); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(false); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78493 "ONH Log Doc InsErr"
{
    PageType = Document;
    SourceTable = "ONH Err Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78494 "ONH Log Doc ValErr"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
                field(Scan; ScanInput) { ApplicationArea = All; trigger OnValidate() begin Log.Add('V'); Error('ONH scan refused'); end; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";
        ScanInput: Text[20];
}

page 78495 "ONH Log Doc Base"
{
    PageType = Document;
    SourceTable = "ONH Log Row";
    ApplicationArea = All;
    layout
    {
        area(Content)
        {
            group(General)
            {
                field(DocumentNo; Rec."No.") { ApplicationArea = All; }
                field(Marker; Rec.Marker) { ApplicationArea = All; }
            }
        }
    }
    trigger OnNewRecord(BelowxRec: Boolean) begin Log.Add('NEW'); end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin Log.Add('INS'); exit(true); end;

    var
        Log: Codeunit "ONH Log";

    protected var
        BaseInput: Text[20];
}

pageextension 78443 "ONH Log Doc Base Ext" extends "ONH Log Doc Base"
{
    layout
    {
        addlast(General)
        {
            field(BaseScan; BaseInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, BaseInput); end; }
            field(OwnScan; OwnInput) { ApplicationArea = All; trigger OnValidate() var Store: Codeunit "ONH Log Store"; begin Store.Apply(Rec, OwnInput); end; }
        }
    }
    var
        OwnInput: Text[20];
}

codeunit 78667 "ONH Log"
{
    SingleInstance = true;

    var
        Trace: Text;

    procedure Reset()
    begin
        Trace := '';
    end;

    procedure Add(Entry: Text)
    begin
        if Trace <> '' then
            Trace += ',';
        Trace += Entry;
    end;

    procedure Get(): Text
    begin
        exit(Trace);
    end;
}

codeunit 78668 "ONH Log Store"
{
    procedure Apply(var Header: Record "ONH Log Row"; Scanned: Text[20])
    var
        Stored: Record "ONH Log Row";
        Log: Codeunit "ONH Log";
        Found: Boolean;
    begin
        Found := Header.Get(Header."No.");
        Log.Add('V(found=' + Format(Found) + ' n=' + Format(Stored.Count()) + ')');
        if Found then begin
            Header.Payload := Scanned;
            Header.Modify();
        end;
    end;

    procedure Look(Header: Record "ONH Log Row")
    var
        Stored: Record "ONH Log Row";
        Log: Codeunit "ONH Log";
    begin
        Log.Add('V(found=' + Format(Stored.Get(Header."No.")) + ' n=' + Format(Stored.Count()) + ')');
    end;
}

codeunit 78669 "ONH Focus Cell Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Document_Control()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Document_OnValidateWithoutWrite()
    var
        P: TestPage "ONH Log Doc Harmless";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Document_VariableWithoutOnValidate()
    var
        P: TestPage "ONH Log Doc NoTrigger";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I n=1 [DOC-01||] closed: NEW,INS,T-I,T-M n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Document_VariableIsFirstControl()
    var
        P: TestPage "ONH Log Doc First";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,V(found=No n=0) n=0 closed: NEW,V(found=No n=0) n=0', F + ' closed: ' + State());
    end;

    [Test]
    procedure Card_OpenNew()
    var
        P: TestPage "ONH Log Card";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure ListPlus_OpenNew()
    var
        P: TestPage "ONH Log ListPlus";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure Worksheet_VariableInRepeater()
    var
        P: TestPage "ONH Log Worksheet";
    begin
        Initialize();
        Commit();
        asserterror P.OpenNew();
        Check('The view mode ''Create'' is not supported by the page ID ''78486''.', GetLastErrorText());
    end;

    [Test]
    procedure Worksheet_VariableAboveRepeater()
    var
        P: TestPage "ONH Log Worksheet Top";
    begin
        Initialize();
        Commit();
        asserterror P.OpenNew();
        Check('The view mode ''Create'' is not supported by the page ID ''78487''.', GetLastErrorText());
    end;

    [Test]
    procedure List_VariableInRepeater()
    var
        P: TestPage "ONH Log List";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure List_VariableAboveRepeater()
    var
        P: TestPage "ONH Log List Top";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure CardPart_OpenNew()
    var
        P: TestPage "ONH Log CardPart";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure ListPart_OpenNew()
    var
        P: TestPage "ONH Log ListPart";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure BlankKeyRowAlreadyStored()
    var
        Row: Record "ONH Log Row";
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        Row.Insert();
        P.OpenNew();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=2) n=2 [||] [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=2),T-M n=2 [||] [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure ActivateWithoutSetValue()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Scan.Activate();
        F := State();
        P.Close();
        Check('NEW,INS,T-I n=1 [DOC-01||] closed: NEW,INS,T-I n=1 [DOC-01||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure PageExtensionControlOnBaseVariable()
    var
        P: TestPage "ONH Log Doc Base";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.BaseScan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure PageExtensionControlOnOwnVariable()
    var
        P: TestPage "ONH Log Doc Base";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.OwnScan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=1) n=1 [DOC-01||SCANNED] closed: NEW,INS,T-I,V(found=Yes n=1),T-M n=1 [DOC-01||SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure OpenEditOnEmptyTable()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        P.OpenEdit();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,V(found=No n=0) n=0 closed: NEW,V(found=No n=0) n=0', F + ' closed: ' + State());
    end;

    [Test]
    procedure NewOnOpenEditedDocument()
    var
        Row: Record "ONH Log Row";
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        Row."No." := 'EXISTING';
        Row.Insert();
        P.OpenEdit();
        P.New();
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,V(found=Yes n=2) n=2 [DOC-01||SCANNED] [EXISTING||] closed: NEW,INS,T-I,V(found=Yes n=2),T-M n=2 [DOC-01||SCANNED] [EXISTING||]', F + ' closed: ' + State());
    end;

    [Test]
    procedure FieldTypedBeforeVariable()
    var
        P: TestPage "ONH Log Doc";
        F: Text;
    begin
        Initialize();
        P.OpenNew();
        P.Marker.SetValue('M');
        P.Scan.SetValue('SCANNED');
        F := State();
        P.Close();
        Check('NEW,INS,T-I,T-M,V(found=Yes n=1) n=1 [DOC-01|M|SCANNED] closed: NEW,INS,T-I,T-M,V(found=Yes n=1),T-M n=1 [DOC-01|M|SCANNED]', F + ' closed: ' + State());
    end;

    [Test]
    procedure OnValidateRaises_Error()
    var
        P: TestPage "ONH Log Doc ValErr";
    begin
        Initialize();
        Commit();
        P.OpenNew();
        asserterror P.Scan.SetValue('SCANNED');
        Check('error: Validation error for Field: Scan,  Message = ''ONH scan refused'' trace: NEW,INS,T-I,V key={DOC-01}', 'error: ' + GetLastErrorText() + ' trace: ' + Log.Get() + ' key={' + P.DocumentNo.Value() + '}');
    end;

    local procedure Initialize()
    var
        Row: Record "ONH Log Row";
        ErrRow: Record "ONH Err Row";
    begin
        Row.DeleteAll();
        ErrRow.DeleteAll();
        Log.Reset();
    end;

    local procedure State() T: Text
    var
        Row: Record "ONH Log Row";
    begin
        T := Log.Get() + ' n=' + Format(Row.Count());
        if Row.FindSet() then
            repeat
                T += ' [' + Row."No." + '|' + Row.Marker + '|' + Row.Payload + ']';
            until Row.Next() = 0;
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        if Actual <> Expected then
            Error('Expected {%1}. Got {%2}.', Expected, Actual);
    end;

    var
        Log: Codeunit "ONH Log";
}
