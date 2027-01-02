// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-update-method
// Scope: in-scope. A TestPage host whose field's validation writes the rows of the table its linked ListPart shows and then calls a
//   procedure of the part that runs the part's CurrPage.Update: what the part shows at the next read, and which row triggers run.
// Own objects 83164 to 83172 (LT HVU *)
// Observed: the part shows the value the validation wrote in every cell, with and without Update. With Update the part's
//   OnAfterGetRecord runs twice and then its OnAfterGetCurrRecord; without Update each runs once. No host trigger runs, and reading
//   the part afterwards runs no trigger.
// Pinned nearby: the same write with no CurrPage.Update (HostValidateWritesPartRows.al); a host control's validation that writes
//   the part's rows and runs the part's Update on a ListPlus host (pages/parts/PartReadsAgainHostValidateCells.al).
// Cells (one test each). Head H1 has one stored line with Total 0 unless the cell says otherwise. The table's OnValidate of
//   "Days" sets Total := 100 + Days on every line of the head with Modify().
//   C1 Document host, part on UpdatePropagation = Both, no Update (the control).
//   C2 the host control's OnValidate runs the part's CurrPage.Update(false).
//   C3 as C2 with Update(true).
//   C4 the control's OnValidate (field "Alt Days", no table trigger) writes the lines itself, then Update(false).
//   C5 as C2, the line is typed on the part with New and SetValue, and the part field's OnValidate runs Update(true).
//   C6 as C2 on a Card host.
//   C7 as C2, the part's value is read before the change.
//   C8 as C2, two lines, the test stands on the second.
//   C9 as C2, UpdatePropagation = SubPart.
// Log: hR / hC the host's OnAfterGetRecord / OnAfterGetCurrRecord; R / C the part's OnAfterGetRecord / OnAfterGetCurrRecord
//   with line number and Total; N OnNewRecord, I OnInsertRecord, M OnModifyRecord of the part; tv the table's OnValidate;
//   v the host control's OnValidate; upd[ ]upd around the part's CurrPage.Update; qv the part field's OnValidate.
// Not measured: a part with OnFindRecord or OnNextRecord, two parts.
// BC versions: 27, 28, 29 by CI

table 83164 "LT HVU Head"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; Days; Integer)
        {
            trigger OnValidate()
            var
                Line: Record "LT HVU Line";
                Log: Codeunit "LT HVU Log";
            begin
                Log.Add('tv');
                Line.SetRange("Head No.", "No.");
                if Line.FindSet() then
                    repeat
                        Line.Total := 100 + Days;
                        Line.Modify();
                    until Line.Next() = 0;
            end;
        }
        field(3; "Alt Days"; Integer) { }
    }

    keys
    {
        key(PK; "No.") { Clustered = true; }
    }
}

table 83165 "LT HVU Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Head No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Qty; Integer) { }
        field(4; Total; Integer) { }
    }

    keys
    {
        key(PK; "Head No.", "Line No.") { Clustered = true; }
    }
}

codeunit 83166 "LT HVU Log"
{
    SingleInstance = true;

    var
        Entries: Text;
        Mode: Text;
        AskUpdate: Boolean;

    procedure Start(NewMode: Text; NewAskUpdate: Boolean)
    begin
        Entries := '';
        Mode := NewMode;
        AskUpdate := NewAskUpdate;
    end;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;

    procedure GetMode(): Text
    begin
        exit(Mode);
    end;

    procedure GetAskUpdate(): Boolean
    begin
        exit(AskUpdate);
    end;
}

page 83167 "LT HVU Lines"
{
    PageType = ListPart;
    SourceTable = "LT HVU Line";
    AutoSplitKey = true;
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(LineNo; Rec."Line No.") { ApplicationArea = All; }
                field(Qty; Rec.Qty)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('qv');
                        if Log.GetAskUpdate() then
                            CurrPage.Update(true);
                    end;
                }
                field(Total; Rec.Total) { ApplicationArea = All; }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('R' + Format(Rec."Line No.") + '/' + Format(Rec.Total));
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('C' + Format(Rec."Line No.") + '/' + Format(Rec.Total));
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    begin
        Log.Add('N');
    end;

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        Log.Add('I' + Format(Rec."Line No."));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        Log.Add('M' + Format(Rec."Line No."));
    end;

    var
        Log: Codeunit "LT HVU Log";

    procedure Upd(Save: Boolean)
    begin
        Log.Add('upd[');
        CurrPage.Update(Save);
        Log.Add(']upd');
    end;
}

page 83168 "LT HVU Doc"
{
    PageType = Document;
    SourceTable = "LT HVU Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Days; Rec.Days)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('v');
                        case Log.GetMode() of
                            'F':
                                CurrPage.Lines.Page.Upd(false);
                            'T':
                                CurrPage.Lines.Page.Upd(true);
                        end;
                    end;
                }
                field(AltDays; Rec."Alt Days")
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Line: Record "LT HVU Line";
                    begin
                        Log.Add('v');
                        Line.SetRange("Head No.", Rec."No.");
                        if Line.FindSet() then
                            repeat
                                Line.Total := 100 + Rec."Alt Days";
                                Line.Modify();
                            until Line.Next() = 0;
                        CurrPage.Lines.Page.Upd(false);
                    end;
                }
            }
            part(Lines; "LT HVU Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    var
        Log: Codeunit "LT HVU Log";
}

page 83169 "LT HVU Card"
{
    PageType = Card;
    SourceTable = "LT HVU Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Days; Rec.Days)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('v');
                        CurrPage.Lines.Page.Upd(false);
                    end;
                }
            }
            part(Lines; "LT HVU Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
                UpdatePropagation = Both;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    var
        Log: Codeunit "LT HVU Log";
}

page 83170 "LT HVU Doc SubPart"
{
    PageType = Document;
    SourceTable = "LT HVU Head";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(No; Rec."No.") { ApplicationArea = All; }
                field(Days; Rec.Days)
                {
                    ApplicationArea = All;

                    trigger OnValidate()
                    begin
                        Log.Add('v');
                        CurrPage.Lines.Page.Upd(false);
                    end;
                }
            }
            part(Lines; "LT HVU Lines")
            {
                ApplicationArea = All;
                SubPageLink = "Head No." = field("No.");
                UpdatePropagation = SubPart;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Log.Add('hR');
    end;

    trigger OnAfterGetCurrRecord()
    begin
        Log.Add('hC');
    end;

    var
        Log: Codeunit "LT HVU Log";
}

codeunit 83172 "LT HVU Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Codeunit "LT HVU Log";

    local procedure Seed(Lines: Integer)
    var
        Head: Record "LT HVU Head";
        Line: Record "LT HVU Line";
        I: Integer;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        for I := 1 to Lines do begin
            Line."Head No." := 'H1';
            Line."Line No." := I * 10000;
            Line.Insert();
        end;
    end;

    local procedure Stored() Result: Text
    var
        Line: Record "LT HVU Line";
    begin
        if Line.FindSet() then
            repeat
                Result += Format(Line."Line No.") + '/' + Format(Line.Qty) + '/' + Format(Line.Total) + ';';
            until Line.Next() = 0;
    end;

    [Test]
    procedure C1_Doc_NoUpdate_Control()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(1);
        Log.Start('', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C2_Doc_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(1);
        Log.Start('F', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C3_Doc_UpdateTrue()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(1);
        Log.Start('T', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C4_Doc_ControlWrites_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(1);
        Log.Start('', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Doc.AltDays.SetValue(3);
        Assert.AreEqual('v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C5_Doc_TypedNewLine_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(0);
        Log.Start('F', true);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;N;C0/0;N;C0/0;N;C0/0;', Log.Take(), 'open log');
        Doc.Lines.New();
        Doc.Lines.Qty.SetValue(7);
        Assert.AreEqual('N;C0/0;qv;I20000;hR;hC;R20000/0;R20000/0;C20000/0;', Log.Take(), 'typed log');
        Assert.AreEqual('20000/7/0;', Stored(), 'stored typed');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R20000/103;R20000/103;C20000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('20000/7/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Qty.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('20000/7/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C6_Card_UpdateFalse()
    var
        Card: TestPage "LT HVU Card";
    begin
        Seed(1);
        Log.Start('', false);
        Card.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Card.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Card.Lines.LineNo.Value() + '/' + Card.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C7_Doc_ReadBefore_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(1);
        Log.Start('F', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Assert.AreEqual('10000/0', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part before');
        Assert.AreEqual('', Log.Take(), 'before log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C8_Doc_SecondOfTwo_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc";
    begin
        Seed(2);
        Log.Start('F', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R20000/0;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Assert.IsTrue(Doc.Lines.Last(), 'last');
        Assert.AreEqual('20000/0', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part before');
        Assert.AreEqual('N;C0/0;R20000/0;R20000/0;C20000/0;', Log.Take(), 'before log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R20000/103;R10000/103;R20000/103;R20000/103;C20000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('20000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.IsTrue(Doc.Lines.Previous(), 'previous');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part previous');
        Assert.AreEqual('R10000/103;R10000/103;C10000/103;', Log.Take(), 'previous log');
        Assert.AreEqual('10000/0/103;20000/0/103;', Stored(), 'stored');
    end;

    [Test]
    procedure C9_DocSubPart_UpdateFalse()
    var
        Doc: TestPage "LT HVU Doc SubPart";
    begin
        Seed(1);
        Log.Start('', false);
        Doc.OpenEdit();
        Assert.AreEqual('hR;hC;R10000/0;R10000/0;C10000/0;', Log.Take(), 'open log');
        Doc.Days.SetValue(3);
        Assert.AreEqual('tv;v;upd[;]upd;R10000/103;R10000/103;C10000/103;', Log.Take(), 'setvalue log');
        Assert.AreEqual('10000/103', Doc.Lines.LineNo.Value() + '/' + Doc.Lines.Total.Value(), 'part');
        Assert.AreEqual('', Log.Take(), 'read log');
        Assert.AreEqual('10000/0/103;', Stored(), 'stored');
    end;
}
