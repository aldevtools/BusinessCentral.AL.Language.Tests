// Tests where the OnValidate of a page control or of a table field runs when a page's OnInsertRecord answers No on the
// first write of a new row, and which error the write then raises (al-runner issue 12341).
//   - OnValidate of the field whose write raises the insert runs after OnInsertRecord. Its own error replaces the error
//     of the vetoed insert.
//   - OnValidate of the field written before that runs before OnInsertRecord. After its error the next field cannot be
//     validated, and nothing is inserted.
// A test result is one text: each write and the close with its error or ok, what had run until then, what the page
// shows after the two writes, and the rows as Id, Name / Other. 'V' plus c (control) or t (table field) plus the field
// name is the OnValidate; E1, E2 and E10 are the texts that "PTA Val State".ErrorTag names.
// Measured with a standalone app on a local BC before this file was written.
// Fixtures used: Assert (60021), "PTA Rule Head" (PageTriggerAnswerRules.al), and the objects below.

// At names the one OnValidate that acts, What is 'log', 'other' or 'error'.
codeunit 86028 "PTA Val State"
{
    SingleInstance = true;

    var
        At: Text;
        What: Text;
        T: Text;

    procedure Init(NewAt: Text; NewWhat: Text)
    begin
        At := NewAt;
        What := NewWhat;
        T := '';
    end;

    procedure Log(Entry: Text)
    begin
        T += Entry + ' ';
    end;

    procedure Trace(): Text
    begin
        exit(T.TrimEnd());
    end;

    // Returns true when the OnValidate that called has to write another field.
    procedure Validated(Caller: Text): Boolean
    begin
        if Caller <> At then
            exit(false);
        Log('V' + Caller);
        if What = 'error' then
            Error('boom');
        exit(What = 'other');
    end;

    procedure ErrorTag(E: Text): Text
    begin
        while E.Contains('  ') do
            E := E.Replace('  ', ' ');
        case true of
            E.StartsWith('TestValidation:Validation error for Field: , Message = ''The view is filtered, and the entry is outside the filter. Some actions may not work.'):
                exit('E1');
            E.StartsWith('MissingUIHandler:Unhandled UI: Message The record that you tried to open is not available. The page will close or show the next record.'):
                exit('E2');
            E.StartsWith('TestWrapped:The PTA Val Row does not exist. Identification fields and values: Id=''1'''):
                exit('E10');
        end;
        exit(E);
    end;
}

table 86004 "PTA Val Row"
{
    fields
    {
        field(1; Id; Integer)
        {
            trigger OnValidate()
            var
                S: Codeunit "PTA Val State";
            begin
                if S.Validated('tId') then
                    Other := 'o';
            end;
        }
        field(2; Name; Text[30])
        {
            trigger OnValidate()
            var
                S: Codeunit "PTA Val State";
            begin
                if S.Validated('tName') then
                    Other := 'o';
            end;
        }
        field(3; Other; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        S: Codeunit "PTA Val State";
    begin
        S.Log('Ti');
    end;

    trigger OnModify()
    var
        S: Codeunit "PTA Val State";
    begin
        S.Log('Tm');
    end;
}

page 86014 "PTA Val Card"
{
    PageType = Card;
    SourceTable = "PTA Val Row";

    layout
    {
        area(Content)
        {
            field(Id; Rec.Id)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    if S.Validated('cId') then
                        Rec.Other := 'o';
                end;
            }
            field(Name; Rec.Name)
            {
                ApplicationArea = All;

                trigger OnValidate()
                begin
                    if S.Validated('cName') then
                        Rec.Other := 'o';
                end;
            }
            field(Other; Rec.Other) { ApplicationArea = All; }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Val State";
}

page 86015 "PTA Val List"
{
    PageType = List;
    SourceTable = "PTA Val Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if S.Validated('cId') then
                            Rec.Other := 'o';
                    end;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if S.Validated('cName') then
                            Rec.Other := 'o';
                    end;
                }
                field(Other; Rec.Other) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Val State";
}

page 86016 "PTA Val Part"
{
    PageType = ListPart;
    SourceTable = "PTA Val Row";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if S.Validated('cId') then
                            Rec.Other := 'o';
                    end;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        if S.Validated('cName') then
                            Rec.Other := 'o';
                    end;
                }
                field(Other; Rec.Other) { ApplicationArea = All; }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(false);
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
    end;

    var
        S: Codeunit "PTA Val State";
}

page 86017 "PTA Val Host"
{
    PageType = Card;
    SourceTable = "PTA Rule Head";

    layout
    {
        area(Content)
        {
            field(HeadId; Rec.Id) { ApplicationArea = All; }
            part(Lines; "PTA Val Part") { ApplicationArea = All; }
        }
    }
}

// In a name, Ctl is the control's OnValidate and Tab the table field's; Id or Name is the field; Log only logs, Other
// writes another field, Error raises.
codeunit 86027 "PTA Validate Veto Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        S: Codeunit "PTA Val State";
        Out: Text;

    [Test]
    procedure CardNoValidate()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I} shows 1/b/ C!E2 {I M Tm}  rows=2a/,', Card('', ''), '');
    end;

    [Test]
    procedure CardCtlIdLog()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/ C!E2 {VcId I M Tm}  rows=2a/,', Card('cId', 'log'), '');
    end;

    [Test]
    procedure CardCtlIdOther()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/o C!E2 {VcId I M Tm}  rows=2a/,', Card('cId', 'other'), '');
    end;

    [Test]
    procedure CardCtlIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VcId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VcId} shows 0// C=ok {VcId}  rows=2a/,', Card('cId', 'error'), '');
    end;

    [Test]
    procedure CardCtlNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/ C!E2 {I VcName M Tm}  rows=2a/,', Card('cName', 'log'), '');
    end;

    [Test]
    procedure CardCtlNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/o C!E2 {I VcName M Tm}  rows=2a/,', Card('cName', 'other'), '');
    end;

    [Test]
    procedure CardCtlNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom (Select Refresh to discard errors)'' {I VcName} shows 1// C=ok {I VcName}  rows=2a/,', Card('cName', 'error'), '');
    end;

    [Test]
    procedure CardTabIdLog()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/ C!E2 {VtId I M Tm}  rows=2a/,', Card('tId', 'log'), '');
    end;

    [Test]
    procedure CardTabIdOther()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/o C!E2 {VtId I M Tm}  rows=2a/,', Card('tId', 'other'), '');
    end;

    [Test]
    procedure CardTabIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VtId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VtId} shows 0// C=ok {VtId}  rows=2a/,', Card('tId', 'error'), '');
    end;

    [Test]
    procedure CardTabNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/ C!E2 {I VtName M Tm}  rows=2a/,', Card('tName', 'log'), '');
    end;

    [Test]
    procedure CardTabNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/o C!E2 {I VtName M Tm}  rows=2a/,', Card('tName', 'other'), '');
    end;

    [Test]
    procedure CardTabNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom (Select Refresh to discard errors)'' {I VtName} shows 1// C=ok {I VtName}  rows=2a/,', Card('tName', 'error'), '');
    end;

    [Test]
    procedure ListNoValidate()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I} shows 1/b/ C!E10 {I M Tm}  rows=2a/,', ListPage('', ''), '');
    end;

    [Test]
    procedure ListCtlIdLog()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/ C!E10 {VcId I M Tm}  rows=2a/,', ListPage('cId', 'log'), '');
    end;

    [Test]
    procedure ListCtlIdOther()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/o C!E10 {VcId I M Tm}  rows=2a/,', ListPage('cId', 'other'), '');
    end;

    [Test]
    procedure ListCtlIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VcId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VcId} shows 0// C=ok {VcId}  rows=2a/,', ListPage('cId', 'error'), '');
    end;

    [Test]
    procedure ListCtlNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/ C!E10 {I VcName M Tm}  rows=2a/,', ListPage('cName', 'log'), '');
    end;

    [Test]
    procedure ListCtlNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/o C!E10 {I VcName M Tm}  rows=2a/,', ListPage('cName', 'other'), '');
    end;

    [Test]
    procedure ListCtlNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom'' {I VcName} shows 1// C=ok {I VcName}  rows=2a/,', ListPage('cName', 'error'), '');
    end;

    [Test]
    procedure ListTabIdLog()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/ C!E10 {VtId I M Tm}  rows=2a/,', ListPage('tId', 'log'), '');
    end;

    [Test]
    procedure ListTabIdOther()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/o C!E10 {VtId I M Tm}  rows=2a/,', ListPage('tId', 'other'), '');
    end;

    [Test]
    procedure ListTabIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VtId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VtId} shows 0// C=ok {VtId}  rows=2a/,', ListPage('tId', 'error'), '');
    end;

    [Test]
    procedure ListTabNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/ C!E10 {I VtName M Tm}  rows=2a/,', ListPage('tName', 'log'), '');
    end;

    [Test]
    procedure ListTabNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/o C!E10 {I VtName M Tm}  rows=2a/,', ListPage('tName', 'other'), '');
    end;

    [Test]
    procedure ListTabNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom'' {I VtName} shows 1// C=ok {I VtName}  rows=2a/,', ListPage('tName', 'error'), '');
    end;

    [Test]
    procedure PartNoValidate()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I} shows 1/b/ C!E10 {I M Tm}  rows=2a/,', Part('', ''), '');
    end;

    [Test]
    procedure PartCtlIdLog()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/ C!E10 {VcId I M Tm}  rows=2a/,', Part('cId', 'log'), '');
    end;

    [Test]
    procedure PartCtlIdOther()
    begin
        Assert.AreEqual('k=ok {VcId} n!E1 {VcId I} shows 1/b/o C!E10 {VcId I M Tm}  rows=2a/,', Part('cId', 'other'), '');
    end;

    [Test]
    procedure PartCtlIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VcId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VcId} shows 0// C=ok {VcId}  rows=2a/,', Part('cId', 'error'), '');
    end;

    [Test]
    procedure PartCtlNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/ C!E10 {I VcName M Tm}  rows=2a/,', Part('cName', 'log'), '');
    end;

    [Test]
    procedure PartCtlNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VcName} shows 1/b/o C!E10 {I VcName M Tm}  rows=2a/,', Part('cName', 'other'), '');
    end;

    [Test]
    procedure PartCtlNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom'' {I VcName} shows 1// C=ok {I VcName}  rows=2a/,', Part('cName', 'error'), '');
    end;

    [Test]
    procedure PartTabIdLog()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/ C!E10 {VtId I M Tm}  rows=2a/,', Part('tId', 'log'), '');
    end;

    [Test]
    procedure PartTabIdOther()
    begin
        Assert.AreEqual('k=ok {VtId} n!E1 {VtId I} shows 1/b/o C!E10 {VtId I M Tm}  rows=2a/,', Part('tId', 'other'), '');
    end;

    [Test]
    procedure PartTabIdError()
    begin
        Assert.AreEqual('k!TestValidation:Validation error for Field: Id, Message = ''boom'' {VtId} n!TestValidation:Validation error for Field: Name, Message = ''This field cannot be validated since the key fields are not valid.'' {VtId} shows 0// C=ok {VtId}  rows=2a/,', Part('tId', 'error'), '');
    end;

    [Test]
    procedure PartTabNameLog()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/ C!E10 {I VtName M Tm}  rows=2a/,', Part('tName', 'log'), '');
    end;

    [Test]
    procedure PartTabNameOther()
    begin
        Assert.AreEqual('k=ok {} n!E1 {I VtName} shows 1/b/o C!E10 {I VtName M Tm}  rows=2a/,', Part('tName', 'other'), '');
    end;

    [Test]
    procedure PartTabNameError()
    begin
        Assert.AreEqual('k=ok {} n!TestValidation:Validation error for Field: Name, Message = ''boom'' {I VtName} shows 1// C=ok {I VtName}  rows=2a/,', Part('tName', 'error'), '');
    end;

    // Row 2 alone and one head row for the part's host, committed.
    local procedure Start(At: Text; What: Text)
    var
        Row: Record "PTA Val Row";
        Head: Record "PTA Rule Head";
    begin
        Row.DeleteAll();
        Row.Id := 2;
        Row.Name := 'a';
        Row.Insert();
        Head.DeleteAll();
        Head.Init();
        Head.Insert();
        S.Init(At, What);
        Out := '';
        Commit();
        ClearLastError();
    end;

    local procedure Note(Step: Text; Ok: Boolean)
    begin
        if Ok then
            Out += Step + '=ok '
        else
            Out += Step + '!' + S.ErrorTag(GetLastErrorCode() + ':' + GetLastErrorText()) + ' ';
        Out += '{' + S.Trace() + '} ';
        ClearLastError();
    end;

    local procedure Finish(): Text
    var
        Row: Record "PTA Val Row";
        Rows: Text;
    begin
        if Row.FindSet() then
            repeat
                Rows += Format(Row.Id) + Row.Name + '/' + Row.Other + ',';
            until Row.Next() = 0;
        exit(Out + ' rows=' + Rows);
    end;

    local procedure Card(At: Text; What: Text): Text
    var
        P: TestPage "PTA Val Card";
    begin
        Start(At, What);
        P.OpenNew();
        Note('k', CardId(P));
        Note('n', CardName(P));
        Out += 'shows ' + P.Id.Value + '/' + P.Name.Value + '/' + P.Other.Value + ' ';
        Note('C', CardClose(P));
        exit(Finish());
    end;

    [TryFunction]
    local procedure CardId(var P: TestPage "PTA Val Card")
    begin
        P.Id.SetValue(1);
    end;

    [TryFunction]
    local procedure CardName(var P: TestPage "PTA Val Card")
    begin
        P.Name.SetValue('b');
    end;

    [TryFunction]
    local procedure CardClose(var P: TestPage "PTA Val Card")
    begin
        P.Close();
    end;

    local procedure ListPage(At: Text; What: Text): Text
    var
        P: TestPage "PTA Val List";
    begin
        Start(At, What);
        P.OpenNew();
        Note('k', ListId(P));
        Note('n', ListName(P));
        Out += 'shows ' + P.Id.Value + '/' + P.Name.Value + '/' + P.Other.Value + ' ';
        Note('C', ListClose(P));
        exit(Finish());
    end;

    [TryFunction]
    local procedure ListId(var P: TestPage "PTA Val List")
    begin
        P.Id.SetValue(1);
    end;

    [TryFunction]
    local procedure ListName(var P: TestPage "PTA Val List")
    begin
        P.Name.SetValue('b');
    end;

    [TryFunction]
    local procedure ListClose(var P: TestPage "PTA Val List")
    begin
        P.Close();
    end;

    local procedure Part(At: Text; What: Text): Text
    var
        P: TestPage "PTA Val Host";
    begin
        Start(At, What);
        P.OpenEdit();
        P.Lines.New();
        Note('k', PartId(P));
        Note('n', PartName(P));
        Out += 'shows ' + P.Lines.Id.Value + '/' + P.Lines.Name.Value + '/' + P.Lines.Other.Value + ' ';
        Note('C', PartClose(P));
        exit(Finish());
    end;

    [TryFunction]
    local procedure PartId(var P: TestPage "PTA Val Host")
    begin
        P.Lines.Id.SetValue(1);
    end;

    [TryFunction]
    local procedure PartName(var P: TestPage "PTA Val Host")
    begin
        P.Lines.Name.SetValue('b');
    end;

    [TryFunction]
    local procedure PartClose(var P: TestPage "PTA Val Host")
    begin
        P.Close();
    end;
}
