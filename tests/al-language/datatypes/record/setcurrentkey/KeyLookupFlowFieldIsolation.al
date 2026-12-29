// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope
// Fixtures used: Assert; own tables 52260 and 52261, test codeunit 52262 (and 52263 in KeyLookupFlowFieldIsolationCalls.al)
// Probe (al-runner issue 7427): Record.ReadIsolation on a record whose current key holds a Lookup FlowField.
// Area: the isolation level (none set, ReadCommitted, ReadUncommitted, RepeatableRead, UpdLock, Default) crossed with the read method, on a Date
//   lookup that stands after two stored fields with SetRange on them. The lookup type (Date, Code, Integer, Text, Decimal, Boolean) and position
//   (first, after two stored fields) and direction (SetAscending on the lookup, Ascending(false)) crossed with ReadCommitted.
// Facts: the level changes no row, no order and no value read. ReadIsolation() reads the level back. FindSet(true) leaves it at UpdLock.
//   A read on such a record fills the lookup FlowField in the current key without CalcFields.
// Seed: three documents, one line each with item ITEM, and one line of document A with item OTHER that the filters leave out. Each lookup field
//   orders the documents differently from the document number.
// Not measured: a temporary record, a second session that holds a lock, two lookup FlowFields in one key, a lookup in a table extension.
// BC versions: measured on 28.5; the corpus CI measures 27.5, 28.5 and 29.0

table 52260 "RIF Header"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "No."; Code[20]) { }
        field(2; "Document Date"; Date) { }
        field(3; "Customer No."; Code[20]) { }
        field(4; Rank; Integer) { }
        field(5; Name; Text[30]) { }
        field(6; Amount; Decimal) { }
        field(7; Urgent; Boolean) { }
        field(8; "Posted At"; DateTime) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 52261 "RIF Line"
{
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Document No."; Code[20]) { }
        field(2; "Line No."; Integer) { }
        field(3; Type; Option) { OptionMembers = Normal,Special; }
        field(4; "Item No."; Code[20]) { }
        field(5; "Document Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header"."Document Date" where("No." = field("Document No.")));
            Editable = false;
        }
        field(6; "Customer No."; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header"."Customer No." where("No." = field("Document No.")));
            Editable = false;
        }
        field(7; Rank; Integer)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header".Rank where("No." = field("Document No.")));
            Editable = false;
        }
        field(8; Name; Text[30])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header".Name where("No." = field("Document No.")));
            Editable = false;
        }
        field(9; Amount; Decimal)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header".Amount where("No." = field("Document No.")));
            Editable = false;
        }
        field(10; Urgent; Boolean)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header".Urgent where("No." = field("Document No.")));
            Editable = false;
        }
        field(11; Note; Integer) { }
        field(12; "Posted At"; DateTime)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header"."Posted At" where("No." = field("Document No.")));
            Editable = false;
        }
    }
    keys { key(PK; "Document No.", "Line No.") { Clustered = true; } }
}

codeunit 52262 "RIF Read Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;

    // The reporter's shapes.
    [Test]
    procedure FlowFieldAfterStoredFields_Order()
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, 0);
        Check('BCA', Order(Line));
    end;

    [Test]
    procedure ReadCommittedThenFindLast()
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, 1);
        Line.FindLast();
        Check('A', Line."Document No.");
    end;

    [Test]
    procedure CodeFlowFieldFirst_Order()
    var
        Line: Record "RIF Line";
    begin
        Seed();
        Line.SetCurrentKey("Customer No.", "Document No.", "Line No.");
        Line.SetRange("Item No.", 'ITEM');
        Check('CBA', Order(Line));
    end;

    [Test]
    procedure ChangedHeaderDate_Order()
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Prepare(Line, 0);
        Header.Get('A');
        Header."Document Date" := 20260101D;
        Header.Modify();
        Check('ABC', Order(Line));
    end;

    [Test]
    procedure DeletedHeaderHasBlankDate_Order()
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Prepare(Line, 0);
        Header.Get('A');
        Header.Delete();
        Check('ABC', Order(Line));
    end;

    // Isolation level crossed with the read method, one key type (Date, after stored fields).
    [Test]
    procedure NoIsolation_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=Default', Ends(0));
    end;

    [Test]
    procedure ReadCommitted_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=ReadCommitted', Ends(1));
    end;

    [Test]
    procedure ReadUncommitted_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=ReadUncommitted', Ends(2));
    end;

    [Test]
    procedure RepeatableRead_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=RepeatableRead', Ends(3));
    end;

    [Test]
    procedure UpdLock_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=UpdLock', Ends(4));
    end;

    [Test]
    procedure Default_FindEnds()
    begin
        Check('first=Yes:B last=Yes:A row=A/10000/ITEM/2026-01-10 calc=2026-01-10 dash=Yes:B plus=Yes:A iso=Default', Ends(5));
    end;

    [Test]
    procedure NoIsolation_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(0));
    end;

    [Test]
    procedure ReadCommitted_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(1));
    end;

    [Test]
    procedure ReadUncommitted_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(2));
    end;

    [Test]
    procedure RepeatableRead_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(3));
    end;

    [Test]
    procedure UpdLock_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(4));
    end;

    [Test]
    procedure Default_Loops()
    begin
        Check('set=BCA back=ACB update=BCA row=A/10000/ITEM/2026-01-10 iso=UpdLock', Loops(5));
    end;

    [Test]
    procedure NoIsolation_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=Default', Positioned(0));
    end;

    [Test]
    procedure ReadCommitted_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=ReadCommitted', Positioned(1));
    end;

    [Test]
    procedure ReadUncommitted_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=ReadUncommitted', Positioned(2));
    end;

    [Test]
    procedure RepeatableRead_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=RepeatableRead', Positioned(3));
    end;

    [Test]
    procedure UpdLock_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=UpdLock', Positioned(4));
    end;

    [Test]
    procedure Default_NextFromRow()
    begin
        Check('C+1=1:A C-1=-1:B A+1=0:A B+2=2:A eq=Yes:C gt=Yes:A lt=Yes:B iso=Default', Positioned(5));
    end;

    [Test]
    procedure NoIsolation_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=Default count2=3 order=BCA', Counting(0));
    end;

    [Test]
    procedure ReadCommitted_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=ReadCommitted count2=3 order=BCA', Counting(1));
    end;

    [Test]
    procedure ReadUncommitted_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=ReadUncommitted count2=3 order=BCA', Counting(2));
    end;

    [Test]
    procedure RepeatableRead_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=RepeatableRead count2=3 order=BCA', Counting(3));
    end;

    [Test]
    procedure UpdLock_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=UpdLock count2=3 order=BCA', Counting(4));
    end;

    [Test]
    procedure Default_IsEmptyCountGet()
    begin
        Check('empty=No count=3 get=Yes:C/10000/ITEM/2026-01-07 getFilteredOut=Yes:A/20000/OTHER/2026-01-10 iso=Default count2=3 order=BCA', Counting(5));
    end;

    // Key type and position crossed with one level (ReadCommitted).
    [Test]
    procedure DateFirst_ReadCommitted()
    begin
        Check('asc=BCA first=B last=A fieldDesc=ACB last=B desc=ACB last=B', KeyCell(1, true));
    end;

    [Test]
    procedure DateMiddle_ReadCommitted()
    begin
        Check('asc=BCA first=B last=A fieldDesc=ACB last=B desc=ACB last=B', KeyCell(1, false));
    end;

    [Test]
    procedure CodeFirst_ReadCommitted()
    begin
        Check('asc=CBA first=C last=A fieldDesc=ABC last=C desc=ABC last=C', KeyCell(2, true));
    end;

    [Test]
    procedure CodeMiddle_ReadCommitted()
    begin
        Check('asc=CBA first=C last=A fieldDesc=ABC last=C desc=ABC last=C', KeyCell(2, false));
    end;

    [Test]
    procedure IntegerFirst_ReadCommitted()
    begin
        Check('asc=CAB first=C last=B fieldDesc=BAC last=C desc=BAC last=C', KeyCell(3, true));
    end;

    [Test]
    procedure IntegerMiddle_ReadCommitted()
    begin
        Check('asc=CAB first=C last=B fieldDesc=BAC last=C desc=BAC last=C', KeyCell(3, false));
    end;

    [Test]
    procedure TextFirst_ReadCommitted()
    begin
        Check('asc=BAC first=B last=C fieldDesc=CAB last=B desc=CAB last=B', KeyCell(4, true));
    end;

    [Test]
    procedure TextMiddle_ReadCommitted()
    begin
        Check('asc=BAC first=B last=C fieldDesc=CAB last=B desc=CAB last=B', KeyCell(4, false));
    end;

    [Test]
    procedure DecimalFirst_ReadCommitted()
    begin
        Check('asc=ACB first=A last=B fieldDesc=BCA last=A desc=BCA last=A', KeyCell(5, true));
    end;

    [Test]
    procedure DecimalMiddle_ReadCommitted()
    begin
        Check('asc=ACB first=A last=B fieldDesc=BCA last=A desc=BCA last=A', KeyCell(5, false));
    end;

    [Test]
    procedure BooleanFirst_ReadCommitted()
    begin
        Check('asc=BAC first=B last=C fieldDesc=ACB last=B desc=CAB last=B', KeyCell(6, true));
    end;

    [Test]
    procedure BooleanMiddle_ReadCommitted()
    begin
        Check('asc=BAC first=B last=C fieldDesc=ACB last=B desc=CAB last=B', KeyCell(6, false));
    end;

    local procedure Ends(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, Level);
        Result := 'first=' + Format(Line.FindFirst()) + ':' + Line."Document No.";
        Result += ' last=' + Format(Line.FindLast()) + ':' + Line."Document No.";
        Result += ' row=' + Row(Line);
        Line.CalcFields("Document Date");
        Result += ' calc=' + Format(Line."Document Date", 0, 9);
        Result += ' dash=' + Format(Line.Find('-')) + ':' + Line."Document No.";
        Result += ' plus=' + Format(Line.Find('+')) + ':' + Line."Document No.";
        Result += ' iso=' + Format(Line.ReadIsolation());
    end;

    local procedure Loops(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, Level);
        Result := 'set=' + Order(Line);
        Result += ' back=';
        if Line.FindLast() then
            repeat
                Result += Line."Document No.";
            until Line.Next(-1) = 0;
        Result += ' update=';
        if Line.FindSet(true) then
            repeat
                Result += Line."Document No.";
            until Line.Next() = 0;
        Result += ' row=' + Row(Line) + ' iso=' + Format(Line.ReadIsolation());
    end;

    local procedure Positioned(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, Level);
        Line.Get('C', 10000);
        Result := 'C+1=' + Format(Line.Next()) + ':' + Line."Document No.";
        Line.Get('C', 10000);
        Result += ' C-1=' + Format(Line.Next(-1)) + ':' + Line."Document No.";
        Line.Get('A', 10000);
        Result += ' A+1=' + Format(Line.Next()) + ':' + Line."Document No.";
        Line.Get('B', 10000);
        Result += ' B+2=' + Format(Line.Next(2)) + ':' + Line."Document No.";
        Line.Get('C', 10000);
        Result += ' eq=' + Format(Line.Find('=')) + ':' + Line."Document No.";
        Result += ' gt=' + Format(Line.Find('>')) + ':' + Line."Document No.";
        Line.Get('C', 10000);
        Result += ' lt=' + Format(Line.Find('<')) + ':' + Line."Document No.";
        Result += ' iso=' + Format(Line.ReadIsolation());
    end;

    local procedure Counting(Level: Integer) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Prepare(Line, Level);
        Result := 'empty=' + Format(Line.IsEmpty()) + ' count=' + Format(Line.Count());
        Result += ' get=' + Format(Line.Get('C', 10000)) + ':' + Row(Line);
        Result += ' getFilteredOut=' + Format(Line.Get('A', 20000)) + ':' + Row(Line);
        Result += ' iso=' + Format(Line.ReadIsolation()) + ' count2=' + Format(Line.Count());
        Result += ' order=' + Order(Line);
    end;

    local procedure KeyCell(KeyType: Integer; First: Boolean) Result: Text
    var
        Line: Record "RIF Line";
    begin
        Seed();
        KeyRead(Line, KeyType, First);
        Result := 'asc=' + Order(Line);
        Line.FindFirst();
        Result += ' first=' + Line."Document No.";
        Line.FindLast();
        Result += ' last=' + Line."Document No.";
        case KeyType of
            1:
                Line.SetAscending("Document Date", false);
            2:
                Line.SetAscending("Customer No.", false);
            3:
                Line.SetAscending(Rank, false);
            4:
                Line.SetAscending(Name, false);
            5:
                Line.SetAscending(Amount, false);
            6:
                Line.SetAscending(Urgent, false);
        end;
        Result += ' fieldDesc=' + Order(Line);
        Line.FindLast();
        Result += ' last=' + Line."Document No.";
        Line.Reset();
        KeyRead(Line, KeyType, First);
        Line.Ascending(false);
        Result += ' desc=' + Order(Line);
        Line.FindLast();
        Result += ' last=' + Line."Document No.";
    end;

    local procedure KeyRead(var Line: Record "RIF Line"; KeyType: Integer; First: Boolean)
    begin
        if First then
            case KeyType of
                1:
                    Line.SetCurrentKey("Document Date", "Document No.", "Line No.");
                2:
                    Line.SetCurrentKey("Customer No.", "Document No.", "Line No.");
                3:
                    Line.SetCurrentKey(Rank, "Document No.", "Line No.");
                4:
                    Line.SetCurrentKey(Name, "Document No.", "Line No.");
                5:
                    Line.SetCurrentKey(Amount, "Document No.", "Line No.");
                6:
                    Line.SetCurrentKey(Urgent, "Document No.", "Line No.");
            end
        else
            case KeyType of
                1:
                    Line.SetCurrentKey(Type, "Item No.", "Document Date", "Document No.", "Line No.");
                2:
                    Line.SetCurrentKey(Type, "Item No.", "Customer No.", "Document No.", "Line No.");
                3:
                    Line.SetCurrentKey(Type, "Item No.", Rank, "Document No.", "Line No.");
                4:
                    Line.SetCurrentKey(Type, "Item No.", Name, "Document No.", "Line No.");
                5:
                    Line.SetCurrentKey(Type, "Item No.", Amount, "Document No.", "Line No.");
                6:
                    Line.SetCurrentKey(Type, "Item No.", Urgent, "Document No.", "Line No.");
            end;
        Line.SetRange(Type, Line.Type::Normal);
        Line.SetRange("Item No.", 'ITEM');
        Line.ReadIsolation(IsolationLevel::ReadCommitted);
    end;

    local procedure Prepare(var Line: Record "RIF Line"; Level: Integer)
    begin
        Seed();
        Line.SetCurrentKey(Type, "Item No.", "Document Date", "Document No.", "Line No.");
        Line.SetRange(Type, Line.Type::Normal);
        Line.SetRange("Item No.", 'ITEM');
        case Level of
            1:
                Line.ReadIsolation(IsolationLevel::ReadCommitted);
            2:
                Line.ReadIsolation(IsolationLevel::ReadUncommitted);
            3:
                Line.ReadIsolation(IsolationLevel::RepeatableRead);
            4:
                Line.ReadIsolation(IsolationLevel::UpdLock);
            5:
                Line.ReadIsolation(IsolationLevel::Default);
        end;
    end;

    local procedure Seed()
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        // By number: A, B, C. Date: B, C, A. Code: C, B, A. Integer: C, A, B. Text: B, A, C. Decimal: A, C, B. Boolean: B, A, C.
        Header.DeleteAll();
        Line.DeleteAll();
        InsertDocument('A', 20260110D, 'C9', 20, 'm', 1.5, true);
        InsertDocument('B', 20260105D, 'C5', 30, 'a', 3.5, false);
        InsertDocument('C', 20260107D, 'C1', 10, 'z', 2.5, true);
        Line."Document No." := 'A';
        Line."Line No." := 20000;
        Line."Item No." := 'OTHER';
        Line.Insert();
    end;

    local procedure InsertDocument(No: Code[20]; DocumentDate: Date; CustomerNo: Code[20]; NewRank: Integer; NewName: Text[30]; NewAmount: Decimal; NewUrgent: Boolean)
    var
        Header: Record "RIF Header";
        Line: Record "RIF Line";
    begin
        Header."No." := No;
        Header."Document Date" := DocumentDate;
        Header."Customer No." := CustomerNo;
        Header.Rank := NewRank;
        Header.Name := NewName;
        Header.Amount := NewAmount;
        Header.Urgent := NewUrgent;
        Header.Insert();
        Line."Document No." := No;
        Line."Line No." := 10000;
        Line."Item No." := 'ITEM';
        Line.Insert();
    end;

    local procedure Order(var Line: Record "RIF Line") Result: Text
    begin
        if Line.FindSet() then
            repeat
                Result += Line."Document No.";
            until Line.Next() = 0;
    end;

    local procedure Row(var Line: Record "RIF Line"): Text
    begin
        exit(Line."Document No." + '/' + Format(Line."Line No.", 0, 9) + '/' + Line."Item No." + '/' + Format(Line."Document Date", 0, 9));
    end;

    local procedure Check(Expected: Text; Actual: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'BC result');
    end;
}
