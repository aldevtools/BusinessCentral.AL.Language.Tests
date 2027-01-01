// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-readisolation-method
// Scope: in-scope
// Fixtures used: Assert; tables 52260 and 52261 (KeyLookupFlowFieldIsolation.al), table extension 52265, test codeunit 52264
// Probe (al-runner issue 7427): a record or RecordRef sorted by a lookup FlowField, after the isolation level is set.
// Area: key (one lookup of each of Date, Code, Integer, Text, Decimal, Boolean, DateTime and an extension field, the same after "Item No.", and
//   Code+Date, Date+Integer, Boolean+Date) x carrier (SetCurrentKey, Record.SetView, RecordRef.GetTable, RecordRef.SetView) x start (fresh buffer,
//   primary key assigned to a row and to no row, Get, Get of the row without a source row, a row outside the filter, FindFirst) x level (none,
//   Default, ReadCommitted, ReadUncommitted, RepeatableRead, UpdLock, LockTable) x 19 methods. A result is the method's answer and the row, then
//   Next(1), Next(-1), Next(-1) with the row after each. A row is document, first digit of the line, and per distinct state of the lookups in the
//   key: v the source's value, 0 blank.
// Facts (all 67,032 combinations measured on 28.5): the answer depends on neither the level nor the carrier. The key matters only through the
//   order of the looked up values (and through "Item No." before them when the buffer holds no item). So the tests give every start, method and
//   key one carrier and level, taking all 28 pairs in turn, and cross every carrier with every level for three keys and two starts.
//   Blank looked up value that no read filled (the Blank tests): Find('=') and Find() find no row, also not the row with that primary key.
// Seed: matrix: three headers; lines A, B, C and E (no header) with item ITEM, and A/20000 with item OTHER that the filter leaves out. Every
//   lookup orders the documents E, C, A, B; a Boolean gives C, E, A, B. Blank tests: also header Z with blank values, one line per document.
// Not measured: a temporary record, a second session that holds a lock, a page background task, descending order in the matrix.
// BC versions: measured on 28.5; the corpus CI measures 27.5, 28.5 and 29.0

tableextension 52265 "RIF Line Ext" extends "RIF Line"
{
    fields
    {
        field(52265; "Ext Date"; Date)
        {
            FieldClass = FlowField;
            CalcFormula = lookup("RIF Header"."Document Date" where("No." = field("Document No.")));
            Editable = false;
        }
    }
}

codeunit 52264 "RIF Matrix Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        Line: Record "RIF Line";
        Ref: RecordRef;
        OnRef: Boolean;
        KeyFields: Text;
        Turn: Integer;

    // Get, GetBySystemId, the reads that reposition: one result for every start.
    [Test]
    procedure PositionedReads_EveryStart()
    var
        StartAt: Text;
    begin
        Seed();
        foreach StartAt in Starts() do
            Check(StartAt, 'Get,Id,Find:-,Find:+,FindFirst,FindLast,FindSet,FindSetT');
    end;

    [Test]
    procedure FreshBuffer_FindAtOrBefore()
    begin
        Run('None', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure FreshBuffer_FindAfter()
    begin
        Run('None', 'Find:=>,Find:>');
    end;

    [Test]
    procedure FreshBuffer_Next()
    begin
        Run('None', 'Next,Prev,Next2');
    end;

    [Test]
    procedure FreshBuffer_Count()
    begin
        Run('None', 'Empty,Count');
    end;

    [Test]
    procedure AssignedKey_FindAtOrBefore()
    begin
        Run('Key', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure AssignedKey_FindAfter()
    begin
        Run('Key', 'Find:=>,Find:>');
    end;

    [Test]
    procedure AssignedKey_Next()
    begin
        Run('Key', 'Next,Prev,Next2');
    end;

    [Test]
    procedure AssignedKey_Count()
    begin
        Run('Key', 'Empty,Count');
    end;

    [Test]
    procedure KeyOfNoRow_FindAtOrBefore()
    begin
        Run('NoRow', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure KeyOfNoRow_FindAfter()
    begin
        Run('NoRow', 'Find:=>,Find:>');
    end;

    [Test]
    procedure KeyOfNoRow_Next()
    begin
        Run('NoRow', 'Next,Prev,Next2');
    end;

    [Test]
    procedure KeyOfNoRow_Count()
    begin
        Run('NoRow', 'Empty,Count');
    end;

    [Test]
    procedure AfterGet_FindAtOrBefore()
    begin
        Run('Get', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure AfterGet_FindAfter()
    begin
        Run('Get', 'Find:=>,Find:>');
    end;

    [Test]
    procedure AfterGet_Next()
    begin
        Run('Get', 'Next,Prev,Next2');
    end;

    [Test]
    procedure AfterGet_Count()
    begin
        Run('Get', 'Empty,Count');
    end;

    [Test]
    procedure AfterGetNoSource_FindAtOrBefore()
    begin
        Run('GetE', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure AfterGetNoSource_FindAfter()
    begin
        Run('GetE', 'Find:=>,Find:>');
    end;

    [Test]
    procedure AfterGetNoSource_Next()
    begin
        Run('GetE', 'Next,Prev,Next2');
    end;

    [Test]
    procedure AfterGetNoSource_Count()
    begin
        Run('GetE', 'Empty,Count');
    end;

    [Test]
    procedure RowOutsideFilter_FindAtOrBefore()
    begin
        Run('Out', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure RowOutsideFilter_FindAfter()
    begin
        Run('Out', 'Find:=>,Find:>');
    end;

    [Test]
    procedure RowOutsideFilter_Next()
    begin
        Run('Out', 'Next,Prev,Next2');
    end;

    [Test]
    procedure RowOutsideFilter_Count()
    begin
        Run('Out', 'Empty,Count');
    end;

    [Test]
    procedure AfterFindFirst_FindAtOrBefore()
    begin
        Run('First', 'Find,Find:=,Find:=<,Find:<');
    end;

    [Test]
    procedure AfterFindFirst_FindAfter()
    begin
        Run('First', 'Find:=>,Find:>');
    end;

    [Test]
    procedure AfterFindFirst_Next()
    begin
        Run('First', 'Next,Prev,Next2');
    end;

    [Test]
    procedure AfterFindFirst_Count()
    begin
        Run('First', 'Empty,Count');
    end;

    [Test]
    procedure EveryCarrierAtEveryLevel()
    var
        StartAt: Text;
        Method: Text;
        KeyForm: Text;
        Carrier: Text;
        Level: Integer;
    begin
        Seed();
        foreach StartAt in 'Key,Get'.Split(',') do
            foreach Method in 'Get,Id,Find,Find:=,Find:=>,Find:=<,Find:>,Find:<,Find:-,Find:+,FindFirst,FindLast,FindSet,FindSetT,Next,Prev,Next2,Empty,Count'.Split(',') do
                foreach KeyForm in 'D,B2,BD'.Split(',') do
                    foreach Carrier in Carriers() do
                        for Level := 0 to 6 do
                            CheckCell(StartAt, Method, KeyForm, Carrier, Level);
    end;

    // The primary key is assigned in code and no read filled the lookups. A: filled values, E: no header, Z: a header with blank values.
    [Test]
    procedure Blank_CodeKey()
    begin
        SeedBlank();
        CheckBlank('C', 'A', 'false A 1 E', 'false A 1 E', 'true E 1 Z', 'false A 1 E');
        CheckBlank('C', 'E', 'false E 1 Z', 'false E 1 Z', 'true E 1 Z', 'true E 1 Z');
        CheckBlank('C', 'Z', 'false Z 1 C', 'false Z 1 C', 'true Z 1 C', 'true Z 1 C');
    end;

    [Test]
    procedure Blank_IntegerKey()
    begin
        SeedBlank();
        CheckBlank('I', 'A', 'false A 1 E', 'false A 1 E', 'true E 1 Z', 'false A 1 E');
        CheckBlank('I', 'E', 'false E 1 Z', 'false E 1 Z', 'true E 1 Z', 'true E 1 Z');
        CheckBlank('I', 'Z', 'false Z 1 C', 'false Z 1 C', 'true Z 1 C', 'true Z 1 C');
    end;

    [Test]
    procedure Blank_TextKey()
    begin
        SeedBlank();
        CheckBlank('T', 'A', 'false A 1 E', 'false A 1 E', 'true E 1 Z', 'false A 1 E');
        CheckBlank('T', 'E', 'false E 1 Z', 'false E 1 Z', 'true E 1 Z', 'true E 1 Z');
        CheckBlank('T', 'Z', 'false Z 1 C', 'false Z 1 C', 'true Z 1 C', 'true Z 1 C');
    end;

    [Test]
    procedure Blank_BooleanKey()
    begin
        SeedBlank();
        CheckBlank('B', 'A', 'false A 1 C', 'false A 1 C', 'true C 1 E', 'false A 1 C');
        CheckBlank('B', 'E', 'false E 1 Z', 'false E 1 Z', 'true E 1 Z', 'true E 1 Z');
        CheckBlank('B', 'Z', 'false Z 1 A', 'false Z 1 A', 'true Z 1 A', 'true Z 1 A');
    end;

    [Test]
    procedure Blank_PrimaryKey_Finds()
    begin
        SeedBlank();
        CheckBlank('P', 'A', 'true A 1 B', 'true A 1 B', 'true A 1 B', 'true A 1 B');
        CheckBlank('P', 'E', 'true E 1 Z', 'true E 1 Z', 'true E 1 Z', 'true E 1 Z');
        CheckBlank('P', 'Z', 'true Z 0 Z', 'true Z 0 Z', 'true Z 0 Z', 'true Z 0 Z');
    end;

    local procedure CheckBlank(KeyForm: Text; No: Code[20]; Equal: Text; NoArgument: Text; EqualOrAfter: Text; EqualOrBefore: Text)
    begin
        CheckBlankCall(KeyForm, No, '=', Equal);
        CheckBlankCall(KeyForm, No, '', NoArgument);
        CheckBlankCall(KeyForm, No, '=>', EqualOrAfter);
        CheckBlankCall(KeyForm, No, '=<', EqualOrBefore);
    end;

    // Which is '' for Find().
    local procedure CheckBlankCall(KeyForm: Text; No: Code[20]; Which: Text; Expected: Text)
    var
        Sorted: Record "RIF Line";
        SortedRef: RecordRef;
        Found: Boolean;
        Steps: Integer;
        Result: Text;
    begin
        SetKey(Sorted, KeyForm);
        SortedRef.GetTable(Sorted);

        Sorted."Document No." := No;
        Sorted."Line No." := 10000;
        if Which = '' then
            Found := Sorted.Find()
        else
            Found := Sorted.Find(Which);
        Result := Format(Found, 0, 9) + ' ' + Sorted."Document No.";
        Steps := Sorted.Next();
        Result += ' ' + Format(Steps) + ' ' + Sorted."Document No.";
        Assert.AreEqual(Expected, Result, 'Record ' + KeyForm + ' ' + No + ' Find ' + Which);

        SortedRef.Field(1).Value := No;
        SortedRef.Field(2).Value := 10000;
        if Which = '' then
            Found := SortedRef.Find()
        else
            Found := SortedRef.Find(Which);
        Result := Format(Found, 0, 9) + ' ' + Format(SortedRef.Field(1).Value);
        Steps := SortedRef.Next();
        Result += ' ' + Format(Steps) + ' ' + Format(SortedRef.Field(1).Value);
        Assert.AreEqual(Expected, Result, 'RecordRef ' + KeyForm + ' ' + No + ' Find ' + Which);
        SortedRef.Close();
    end;

    local procedure Run(StartAt: Text; Methods: Text)
    begin
        Seed();
        Check(StartAt, Methods);
    end;

    // Every key, each with the next of the 28 carrier and level pairs.
    local procedure Check(StartAt: Text; Methods: Text)
    var
        Method: Text;
        KeyForm: Text;
    begin
        foreach Method in Methods.Split(',') do
            foreach KeyForm in 'D,C,I,T,N,B,S,X,D2,C2,I2,T2,N2,B2,S2,CD,DI,BD'.Split(',') do begin
                Turn += 1;
                CheckCell(StartAt, Method, KeyForm, Carriers().Get(Turn mod 4 + 1), Turn mod 7);
            end;
    end;

    local procedure CheckCell(StartAt: Text; Method: Text; KeyForm: Text; Carrier: Text; Level: Integer)
    var
        Result: Text;
    begin
        Prepare(KeyForm, Carrier, StartAt, Level);
        Result := Call(Method) + ':' + Row();
        Result += ' ' + Step(1) + ':' + Row();
        Result += ' ' + Step(-1) + ':' + Row();
        Result += ' ' + Step(-1) + ':' + Row();
        Assert.AreEqual(
            ForKey(Expected(StartAt, Method), KeyForm), Result,
            StartAt + ' ' + Method + ' key ' + KeyForm + ' ' + Carrier + ' level ' + Format(Level));
    end;

    // 'result|key,key=result': the first result holds for every key that no later part names.
    local procedure ForKey(Groups: Text; KeyForm: Text) Result: Text
    var
        Part: Text;
        At: Integer;
    begin
        foreach Part in Groups.Split('|') do begin
            At := StrPos(Part, '=');
            if At = 0 then
                Result := Part
            else
                if (',' + CopyStr(Part, 1, At - 1) + ',').Contains(',' + KeyForm + ',') then
                    exit(CopyStr(Part, At + 1));
        end;
    end;

    local procedure Starts(): List of [Text]
    begin
        exit('None,Key,NoRow,Get,GetE,Out,First'.Split(','));
    end;

    local procedure Carriers(): List of [Text]
    begin
        exit('Rec,View,RefGet,RefView'.Split(','));
    end;

    local procedure Seed()
    var
        Header: Record "RIF Header";
        Row: Record "RIF Line";
    begin
        Header.DeleteAll();
        Row.DeleteAll();
        AddHeader('A', 2);
        AddHeader('B', 3);
        AddHeader('C', 1);
        AddLine('A', 10000, 'ITEM');
        AddLine('A', 20000, 'OTHER');
        AddLine('B', 10000, 'ITEM');
        AddLine('B', 20000, 'ITEM');
        AddLine('C', 10000, 'ITEM');
        AddLine('E', 10000, 'ITEM');
    end;

    local procedure SeedBlank()
    var
        Header: Record "RIF Header";
        Row: Record "RIF Line";
    begin
        Header.DeleteAll();
        Row.DeleteAll();
        AddHeader('A', 2);
        AddHeader('B', 3);
        AddHeader('C', 1);
        Header."No." := 'Z';
        Header.Insert();
        AddLine('A', 10000, '');
        AddLine('B', 10000, '');
        AddLine('C', 10000, '');
        AddLine('E', 10000, '');
        AddLine('Z', 10000, '');
    end;

    local procedure AddHeader(No: Code[20]; Rank: Integer)
    var
        Header: Record "RIF Header";
    begin
        Header."No." := No;
        Header."Document Date" := 20260110D + Rank;
        Header."Customer No." := 'K' + Format(Rank);
        Header.Rank := Rank;
        Header.Name := 'k' + Format(Rank);
        Header.Amount := Rank + 0.5;
        Header.Urgent := Rank > 1;
        Header."Posted At" := CreateDateTime(20260110D, 010000T + Rank * 3600000);
        Header.Insert();
    end;

    local procedure AddLine(No: Code[20]; LineNo: Integer; Item: Code[20])
    var
        Row: Record "RIF Line";
    begin
        Row."Document No." := No;
        Row."Line No." := LineNo;
        Row."Item No." := Item;
        Row.Insert();
    end;

    local procedure SetKey(var Sorted: Record "RIF Line"; KeyForm: Text)
    begin
        KeyFields := KeyForm.TrimEnd('2');
        case KeyForm of
            'D':
                Sorted.SetCurrentKey("Document Date");
            'C':
                Sorted.SetCurrentKey("Customer No.");
            'I':
                Sorted.SetCurrentKey(Rank);
            'T':
                Sorted.SetCurrentKey(Name);
            'N':
                Sorted.SetCurrentKey(Amount);
            'B':
                Sorted.SetCurrentKey(Urgent);
            'S':
                Sorted.SetCurrentKey("Posted At");
            'X':
                Sorted.SetCurrentKey("Ext Date");
            'D2':
                Sorted.SetCurrentKey("Item No.", "Document Date");
            'C2':
                Sorted.SetCurrentKey("Item No.", "Customer No.");
            'I2':
                Sorted.SetCurrentKey("Item No.", Rank);
            'T2':
                Sorted.SetCurrentKey("Item No.", Name);
            'N2':
                Sorted.SetCurrentKey("Item No.", Amount);
            'B2':
                Sorted.SetCurrentKey("Item No.", Urgent);
            'S2':
                Sorted.SetCurrentKey("Item No.", "Posted At");
            'CD':
                Sorted.SetCurrentKey("Customer No.", "Document Date");
            'DI':
                Sorted.SetCurrentKey("Document Date", Rank);
            'BD':
                Sorted.SetCurrentKey(Urgent, "Document Date");
            'P':
                Sorted.SetCurrentKey("Document No.", "Line No.");
        end;
    end;

    local procedure Load(No: Code[20]; LineNo: Integer): Boolean
    var
        Row: Record "RIF Line";
    begin
        if not OnRef then
            exit(Line.Get(No, LineNo));
        Row.Get(No, LineNo);
        exit(Ref.Get(Row.RecordId()));
    end;

    local procedure SetLevel(Level: Integer)
    begin
        case Level of
            1:
                if OnRef then
                    Ref.ReadIsolation := IsolationLevel::Default
                else
                    Line.ReadIsolation := IsolationLevel::Default;
            2:
                if OnRef then
                    Ref.ReadIsolation := IsolationLevel::ReadCommitted
                else
                    Line.ReadIsolation := IsolationLevel::ReadCommitted;
            3:
                if OnRef then
                    Ref.ReadIsolation := IsolationLevel::ReadUncommitted
                else
                    Line.ReadIsolation := IsolationLevel::ReadUncommitted;
            4:
                if OnRef then
                    Ref.ReadIsolation := IsolationLevel::RepeatableRead
                else
                    Line.ReadIsolation := IsolationLevel::RepeatableRead;
            5:
                if OnRef then
                    Ref.ReadIsolation := IsolationLevel::UpdLock
                else
                    Line.ReadIsolation := IsolationLevel::UpdLock;
            6:
                if OnRef then
                    Ref.LockTable()
                else
                    Line.LockTable();
        end;
    end;

    // Rec: SetCurrentKey. View: Record.SetView. RefGet: RecordRef.GetTable of a sorted record. RefView: RecordRef.SetView.
    local procedure Prepare(KeyForm: Text; Carrier: Text; StartAt: Text; Level: Integer)
    var
        Sorted: Record "RIF Line";
    begin
        Clear(Line);
        Clear(Ref);
        OnRef := Carrier.StartsWith('Ref');
        SetKey(Sorted, KeyForm);
        Sorted.SetRange("Item No.", 'ITEM');
        case Carrier of
            'Rec':
                begin
                    SetKey(Line, KeyForm);
                    Line.SetRange("Item No.", 'ITEM');
                end;
            'View':
                Line.SetView(Sorted.GetView());
            'RefGet':
                Ref.GetTable(Sorted);
            'RefView':
                begin
                    Ref.Open(Database::"RIF Line");
                    Ref.SetView(Sorted.GetView());
                end;
        end;
        SetLevel(Level);
        case StartAt of
            'Key':
                AssignKey('C', 10000);
            'NoRow':
                AssignKey('D', 10000);
            'Get':
                Load('C', 10000);
            'GetE':
                Load('E', 10000);
            'Out':
                Load('A', 20000);
            'First':
                Call('FindFirst');
        end;
    end;

    local procedure AssignKey(No: Code[20]; LineNo: Integer)
    begin
        if OnRef then begin
            Ref.Field(1).Value := No;
            Ref.Field(2).Value := LineNo;
        end else begin
            Line."Document No." := No;
            Line."Line No." := LineNo;
        end;
    end;

    local procedure Call(Method: Text): Text
    var
        Row: Record "RIF Line";
    begin
        if Method.StartsWith('Find:') then
            if OnRef then
                exit(Format(Ref.Find(Method.Substring(6)), 0, 9))
            else
                exit(Format(Line.Find(Method.Substring(6)), 0, 9));
        case Method of
            'Get':
                exit(Format(Load('A', 10000), 0, 9));
            'Id':
                begin
                    Row.Get('A', 10000);
                    if OnRef then
                        exit(Format(Ref.GetBySystemId(Row.SystemId), 0, 9));
                    exit(Format(Line.GetBySystemId(Row.SystemId), 0, 9));
                end;
            'Find':
                if OnRef then
                    exit(Format(Ref.Find(), 0, 9))
                else
                    exit(Format(Line.Find(), 0, 9));
            'FindFirst':
                if OnRef then
                    exit(Format(Ref.FindFirst(), 0, 9))
                else
                    exit(Format(Line.FindFirst(), 0, 9));
            'FindLast':
                if OnRef then
                    exit(Format(Ref.FindLast(), 0, 9))
                else
                    exit(Format(Line.FindLast(), 0, 9));
            'FindSet':
                if OnRef then
                    exit(Format(Ref.FindSet(), 0, 9))
                else
                    exit(Format(Line.FindSet(), 0, 9));
            'FindSetT':
                if OnRef then
                    exit(Format(Ref.FindSet(true), 0, 9))
                else
                    exit(Format(Line.FindSet(true), 0, 9));
            'Next':
                exit(Step(1));
            'Prev':
                exit(Step(-1));
            'Next2':
                exit(Step(2));
            'Empty':
                if OnRef then
                    exit(Format(Ref.IsEmpty(), 0, 9))
                else
                    exit(Format(Line.IsEmpty(), 0, 9));
            'Count':
                if OnRef then
                    exit(Format(Ref.Count(), 0, 9))
                else
                    exit(Format(Line.Count(), 0, 9));
        end;
    end;

    local procedure Step(By: Integer): Text
    begin
        if OnRef then
            exit(Format(Ref.Next(By), 0, 9));
        exit(Format(Line.Next(By), 0, 9));
    end;

    // '-' for no document. Else document, first digit of the line, and each distinct mark of the key's lookups.
    local procedure Row() Result: Text
    var
        Now: Record "RIF Line";
        Header: Record "RIF Header";
        Source: RecordRef;
        Blank: RecordRef;
        Name: Text;
        Value: Text;
        Mark: Text;
        Marks: Text;
        At: Integer;
    begin
        if OnRef then
            Ref.SetTable(Now)
        else
            Now := Line;
        if Now."Document No." = '' then
            exit('-');
        Result := Now."Document No." + CopyStr(Format(Now."Line No.", 0, 9), 1, 1);
        if Header.Get(Now."Document No.") then;
        Source.GetTable(Header);
        Blank.Open(Database::"RIF Header");
        for At := 1 to StrLen(KeyFields) do begin
            Name := CopyStr(KeyFields, At, 1);
            Value := Looked(Now, Name);
            case Value of
                Format(Blank.Field(HeaderField(Name)).Value, 0, 9):
                    Mark := '0';
                Format(Source.Field(HeaderField(Name)).Value, 0, 9):
                    Mark := 'v';
                else
                    Mark := 'w';
            end;
            if StrPos(Marks, Mark) = 0 then
                Marks += Mark;
        end;
        Result += Marks;
    end;

    local procedure HeaderField(Name: Text): Integer
    begin
        if Name = 'X' then
            exit(2);
        exit(StrPos('DCITNBS', Name) + 1);
    end;

    local procedure Looked(var Now: Record "RIF Line"; Name: Text): Text
    begin
        // A RecordRef shows its own fields, not those that SetTable hands over.
        if OnRef then
            case Name of
                'X':
                    exit(Format(Ref.Field(Now.FieldNo("Ext Date")).Value, 0, 9));
                'S':
                    exit(Format(Ref.Field(Now.FieldNo("Posted At")).Value, 0, 9));
                else
                    exit(Format(Ref.Field(StrPos('DCITNB', Name) + 4).Value, 0, 9));
            end;
        case Name of
            'D':
                exit(Format(Now."Document Date", 0, 9));
            'C':
                exit(Format(Now."Customer No.", 0, 9));
            'I':
                exit(Format(Now.Rank, 0, 9));
            'T':
                exit(Format(Now.Name, 0, 9));
            'N':
                exit(Format(Now.Amount, 0, 9));
            'B':
                exit(Format(Now.Urgent, 0, 9));
            'S':
                exit(Format(Now."Posted At", 0, 9));
            'X':
                exit(Format(Now."Ext Date", 0, 9));
        end;
    end;

    local procedure Expected(StartAt: Text; Method: Text): Text
    begin
        case Method of
            'Get', 'Id':
                exit('true:A1v 1:B1v -1:A1v -1:C1v|B,B2=true:A1v 1:B1v -1:A1v -1:E10|BD=true:A1v 1:B1v -1:A1v -1:C10v');
            'Find:-', 'FindFirst', 'FindSet', 'FindSetT':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:+', 'FindLast':
                exit('true:B2v 0:B2v -1:B1v -1:A1v');
        end;
        case StartAt of
            'None':
                exit(ExpectedFresh(Method));
            'Key':
                exit(ExpectedAssigned(Method));
            'NoRow':
                exit(ExpectedNoRow(Method));
            'Get':
                exit(ExpectedAfterGet(Method));
            'GetE':
                exit(ExpectedAfterGetNoSource(Method));
            'Out':
                exit(ExpectedOutsideFilter(Method));
            'First':
                exit(ExpectedAfterFindFirst(Method));
        end;
    end;

    local procedure ExpectedFresh(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=', 'Find:=<', 'Find:<':
                exit('false:- 1:E10 0:E10 0:E10|B,B2=false:- 1:C10 0:C10 0:C10');
            'Find:=>', 'Find:>':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Next':
                exit('1:E10 1:C1v -1:E10 0:E10|B,B2=1:C10 1:E10 -1:C10 0:C10|BD=1:E10 1:C10v -1:E10 0:E10');
            'Prev':
                exit('0:- 1:E10 0:E10 0:E10|B,B2=0:- 1:C10 0:C10 0:C10');
            'Next2':
                exit('2:C1v 1:A1v -1:C1v -1:E10|B,B2=2:E10 1:A1v -1:E10 -1:C10|BD=2:C10v 1:A1v -1:C10v -1:E10');
            'Empty':
                exit('false:- 1:E10 0:E10 0:E10|B,B2=false:- 1:C10 0:C10 0:C10');
            'Count':
                exit('5:- 1:E10 0:E10 0:E10|B,B2=5:- 1:C10 0:C10 0:C10');
        end;
    end;

    local procedure ExpectedAssigned(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=':
                exit('false:C10 1:E10 0:E10 0:E10|B=false:C10 1:E10 -1:C10 0:C10|B2=false:C10 1:C10 0:C10 0:C10');
            'Find:=>':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:=<':
                exit('false:C10 1:E10 0:E10 0:E10|B=true:C10 1:E10 -1:C10 0:C10|B2=false:C10 1:C10 0:C10 0:C10');
            'Find:>':
                exit('true:E10 1:C1v -1:E10 0:E10|B=true:E10 1:A1v -1:E10 -1:C10|B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:<':
                exit('false:C10 1:E10 0:E10 0:E10|B=false:C10 1:E10 -1:C10 0:C10|B2=false:C10 1:C10 0:C10 0:C10');
            'Next':
                exit('1:E10 1:C1v -1:E10 0:E10|B=1:E10 1:A1v -1:E10 -1:C10|B2=1:C10 1:E10 -1:C10 0:C10|BD=1:E10 1:C10v -1:E10 0:E10');
            'Prev':
                exit('0:C10 1:E10 0:E10 0:E10|B=0:C10 1:E10 -1:C10 0:C10|B2=0:C10 1:C10 0:C10 0:C10');
            'Next2':
                exit('2:C1v 1:A1v -1:C1v -1:E10|B=2:A1v 1:B1v -1:A1v -1:E10|B2=2:E10 1:A1v -1:E10 -1:C10|BD=2:C10v 1:A1v -1:C10v -1:E10');
            'Empty':
                exit('false:C10 1:E10 0:E10 0:E10|B=false:C10 1:E10 -1:C10 0:C10|B2=false:C10 1:C10 0:C10 0:C10');
            'Count':
                exit('5:C10 1:E10 0:E10 0:E10|B=5:C10 1:E10 -1:C10 0:C10|B2=5:C10 1:C10 0:C10 0:C10');
        end;
    end;

    local procedure ExpectedNoRow(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=':
                exit('false:D10 1:E10 0:E10 0:E10|B=false:D10 1:E10 -1:C10 0:C10|B2=false:D10 1:C10 0:C10 0:C10');
            'Find:=>', 'Find:>':
                exit('true:E10 1:C1v -1:E10 0:E10|B=true:E10 1:A1v -1:E10 -1:C10|B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:=<', 'Find:<':
                exit('false:D10 1:E10 0:E10 0:E10|B=true:C10 1:E10 -1:C10 0:C10|B2=false:D10 1:C10 0:C10 0:C10');
            'Next':
                exit('1:E10 1:C1v -1:E10 0:E10|B=1:E10 1:A1v -1:E10 -1:C10|B2=1:C10 1:E10 -1:C10 0:C10|BD=1:E10 1:C10v -1:E10 0:E10');
            'Prev':
                exit('0:D10 1:E10 0:E10 0:E10|B=-1:C10 1:E10 -1:C10 0:C10|B2=0:D10 1:C10 0:C10 0:C10');
            'Next2':
                exit('2:C1v 1:A1v -1:C1v -1:E10|B=2:A1v 1:B1v -1:A1v -1:E10|B2=2:E10 1:A1v -1:E10 -1:C10|BD=2:C10v 1:A1v -1:C10v -1:E10');
            'Empty':
                exit('false:D10 1:E10 0:E10 0:E10|B=false:D10 1:E10 -1:C10 0:C10|B2=false:D10 1:C10 0:C10 0:C10');
            'Count':
                exit('5:D10 1:E10 0:E10 0:E10|B=5:D10 1:E10 -1:C10 0:C10|B2=5:D10 1:C10 0:C10 0:C10');
        end;
    end;

    local procedure ExpectedAfterGet(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=', 'Find:=>', 'Find:=<':
                exit('true:C1v 1:A1v -1:C1v -1:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=true:C10v 1:A1v -1:C10v -1:E10');
            'Find:>':
                exit('true:A1v 1:B1v -1:A1v -1:C1v|B,B2=true:E10 1:A1v -1:E10 -1:C10|BD=true:A1v 1:B1v -1:A1v -1:C10v');
            'Find:<':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=false:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Next':
                exit('1:A1v 1:B1v -1:A1v -1:C1v|B,B2=1:E10 1:A1v -1:E10 -1:C10|BD=1:A1v 1:B1v -1:A1v -1:C10v');
            'Prev':
                exit('-1:E10 1:C1v -1:E10 0:E10|B,B2=0:C10 1:E10 -1:C10 0:C10|BD=-1:E10 1:C10v -1:E10 0:E10');
            'Next2':
                exit('2:B1v 1:B2v -1:B1v -1:A1v|B,B2=2:A1v 1:B1v -1:A1v -1:E10');
            'Empty':
                exit('false:C1v 1:A1v -1:C1v -1:E10|B,B2=false:C10 1:E10 -1:C10 0:C10|BD=false:C10v 1:A1v -1:C10v -1:E10');
            'Count':
                exit('5:C1v 1:A1v -1:C1v -1:E10|B,B2=5:C10 1:E10 -1:C10 0:C10|BD=5:C10v 1:A1v -1:C10v -1:E10');
        end;
    end;

    local procedure ExpectedAfterGetNoSource(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=', 'Find:=>', 'Find:=<':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=true:E10 1:A1v -1:E10 -1:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:>':
                exit('true:C1v 1:A1v -1:C1v -1:E10|B,B2=true:A1v 1:B1v -1:A1v -1:E10|BD=true:C10v 1:A1v -1:C10v -1:E10');
            'Find:<':
                exit('false:E10 1:C1v -1:E10 0:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=false:E10 1:C10v -1:E10 0:E10');
            'Next':
                exit('1:C1v 1:A1v -1:C1v -1:E10|B,B2=1:A1v 1:B1v -1:A1v -1:E10|BD=1:C10v 1:A1v -1:C10v -1:E10');
            'Prev':
                exit('0:E10 1:C1v -1:E10 0:E10|B,B2=-1:C10 1:E10 -1:C10 0:C10|BD=0:E10 1:C10v -1:E10 0:E10');
            'Next2':
                exit('2:A1v 1:B1v -1:A1v -1:C1v|B,B2=2:B1v 1:B2v -1:B1v -1:A1v|BD=2:A1v 1:B1v -1:A1v -1:C10v');
            'Empty':
                exit('false:E10 1:C1v -1:E10 0:E10|B,B2=false:E10 1:A1v -1:E10 -1:C10|BD=false:E10 1:C10v -1:E10 0:E10');
            'Count':
                exit('5:E10 1:C1v -1:E10 0:E10|B,B2=5:E10 1:A1v -1:E10 -1:C10|BD=5:E10 1:C10v -1:E10 0:E10');
        end;
    end;

    local procedure ExpectedOutsideFilter(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=':
                exit('false:A2v 1:B1v -1:A1v -1:C1v|D2,C2,I2,T2,N2,B2,S2=false:A2v 0:A2v -1:B2v -1:B1v|B=false:A2v 1:B1v -1:A1v -1:E10|BD=false:A2v 1:B1v -1:A1v -1:C10v');
            'Find:=>', 'Find:>':
                exit('true:B1v 1:B2v -1:B1v -1:A1v|D2,C2,I2,T2,N2,B2,S2=false:A2v 0:A2v -1:B2v -1:B1v');
            'Find:=<', 'Find:<':
                exit('true:A1v 1:B1v -1:A1v -1:C1v|D2,C2,I2,T2,N2,B2,S2=true:B2v 0:B2v -1:B1v -1:A1v|B=true:A1v 1:B1v -1:A1v -1:E10|BD=true:A1v 1:B1v -1:A1v -1:C10v');
            'Next':
                exit('1:B1v 1:B2v -1:B1v -1:A1v|D2,C2,I2,T2,N2,B2,S2=0:A2v 0:A2v -1:B2v -1:B1v');
            'Prev':
                exit('-1:A1v 1:B1v -1:A1v -1:C1v|D2,C2,I2,T2,N2,B2,S2=-1:B2v 0:B2v -1:B1v -1:A1v|B=-1:A1v 1:B1v -1:A1v -1:E10|BD=-1:A1v 1:B1v -1:A1v -1:C10v');
            'Next2':
                exit('2:B2v 0:B2v -1:B1v -1:A1v|D2,C2,I2,T2,N2,B2,S2=0:A2v 0:A2v -1:B2v -1:B1v');
            'Empty':
                exit('false:A2v 1:B1v -1:A1v -1:C1v|D2,C2,I2,T2,N2,B2,S2=false:A2v 0:A2v -1:B2v -1:B1v|B=false:A2v 1:B1v -1:A1v -1:E10|BD=false:A2v 1:B1v -1:A1v -1:C10v');
            'Count':
                exit('5:A2v 1:B1v -1:A1v -1:C1v|D2,C2,I2,T2,N2,B2,S2=5:A2v 0:A2v -1:B2v -1:B1v|B=5:A2v 1:B1v -1:A1v -1:E10|BD=5:A2v 1:B1v -1:A1v -1:C10v');
        end;
    end;

    local procedure ExpectedAfterFindFirst(Method: Text): Text
    begin
        case Method of
            'Find', 'Find:=', 'Find:=>', 'Find:=<':
                exit('true:E10 1:C1v -1:E10 0:E10|B,B2=true:C10 1:E10 -1:C10 0:C10|BD=true:E10 1:C10v -1:E10 0:E10');
            'Find:>':
                exit('true:C1v 1:A1v -1:C1v -1:E10|B,B2=true:E10 1:A1v -1:E10 -1:C10|BD=true:C10v 1:A1v -1:C10v -1:E10');
            'Find:<':
                exit('false:E10 1:C1v -1:E10 0:E10|B,B2=false:C10 1:E10 -1:C10 0:C10|BD=false:E10 1:C10v -1:E10 0:E10');
            'Next':
                exit('1:C1v 1:A1v -1:C1v -1:E10|B,B2=1:E10 1:A1v -1:E10 -1:C10|BD=1:C10v 1:A1v -1:C10v -1:E10');
            'Prev':
                exit('0:E10 1:C1v -1:E10 0:E10|B,B2=0:C10 1:E10 -1:C10 0:C10|BD=0:E10 1:C10v -1:E10 0:E10');
            'Next2':
                exit('2:A1v 1:B1v -1:A1v -1:C1v|B,B2=2:A1v 1:B1v -1:A1v -1:E10|BD=2:A1v 1:B1v -1:A1v -1:C10v');
            'Empty':
                exit('false:E10 1:C1v -1:E10 0:E10|B,B2=false:C10 1:E10 -1:C10 0:C10|BD=false:E10 1:C10v -1:E10 0:E10');
            'Count':
                exit('5:E10 1:C1v -1:E10 0:E10|B,B2=5:C10 1:E10 -1:C10 0:C10|BD=5:E10 1:C10v -1:E10 0:E10');
        end;
    end;
}
