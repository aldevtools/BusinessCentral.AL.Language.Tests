// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160)
// Probe: al-runner issue 10646 (runner pull request 11262, review round 4).
// Area: a copy of a variable with a filter in filter group 1 (Flag = true, rows 2 and 4 of 1 to 5), read after the filter
//   was taken back. Loops with every way to find the first row, with a call before the loop and a call in the loop body.
//   The copy is made with RecordRef.GetTable and SetTable when a test names no other way. Assign (":=") copies no filter: those
//   cells show nothing about an old filter. LiveAssign: such a copy while the filter is set.
//   SameFilter: no copy, the variable set the same filter itself. ByValue: a by-value parameter. RecordRef: GetTable of the copy after the take-back; RefMadeBefore: GetTable before it.
//   "Live": the filter was not taken back. Setter, Second, SecondThenSetter: who changed the filter and who took it back.
//   NextCodeunit: the copy was made (Record.Copy or SetTable) and the filter taken back in the test codeunit before this one
//   ("REC FG1 SL First Codeunit"). When that codeunit did not run in this session, the holder makes the copy itself.
// singleinstance-shared-on-purpose: "REC FG1 SL Holder" carries the copies from the first test codeunit to the second one,
//   which is what the NextCodeunit tests measure. No result depends on the order: the holder makes the copies when they are missing.
// BC versions: 28.5 (measured with a standalone app); 27.5 and 29.0 by the corpus CI

table 63302 "REC FG1 SL Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Txt; Text[20]) { }
        field(5; Fl; Boolean) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByTag; Tag) { }
    }
}

table 63303 "REC FG1 SL Held Rows"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Tag; Integer) { }
        field(3; Flag; Boolean) { }
        field(4; Txt; Text[20]) { }
        field(5; Fl; Boolean) { FieldClass = FlowFilter; }
    }

    keys
    {
        key(PK; Id) { Clustered = true; }
        key(ByTag; Tag) { }
    }
}

codeunit 63305 "REC FG1 SL Log"
{
    SingleInstance = true;

    var
        SeenIds: Text;

    procedure Start()
    begin
        SeenIds := '';
    end;

    procedure Add(Id: Integer)
    begin
        SeenIds += Format(Id) + ' ';
    end;

    procedure Seen(): Text
    begin
        exit(SeenIds);
    end;
}

page 63304 "REC FG1 SL Page"
{
    PageType = List;
    SourceTable = "REC FG1 SL Rows";

    layout
    {
        area(Content)
        {
            repeater(Rows)
            {
                field(Id; Rec.Id) { ApplicationArea = All; }
            }
        }
    }
}

report 63300 "REC FG1 SL Report"
{
    ProcessingOnly = true;

    dataset
    {
        dataitem(Rows; "REC FG1 SL Rows")
        {
            trigger OnAfterGetRecord()
            var
                Log: Codeunit "REC FG1 SL Log";
            begin
                Log.Add(Rows.Id);
            end;
        }
    }
}

codeunit 63307 "REC FG1 SL Lib"
{
    procedure Seed()
    var
        Sd: Record "REC FG1 SL Rows";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 5 do begin
            Sd.Id := I;
            Sd.Tag := 6 - I;
            Sd.Flag := I mod 2 = 0;
            Sd.Txt := '';
            Sd.Insert();
        end;
    end;

    // Make 1: the setter takes the filter back. 2: a second variable changes the filter and takes it back. 3: a second
    // variable changes it, the setter takes it back. 4: nobody takes it back. Form: how the copy is made, in CopyTo; 5 is no
    // copy: the variable sets the same filter itself.
    procedure MakeCopy(var C: Record "REC FG1 SL Rows"; Make: Integer; Form: Integer)
    var
        A, B : Record "REC FG1 SL Rows";
    begin
        A.FilterGroup(1);
        A.SetRange(Flag, true);
        A.FilterGroup(0);
        if Make in [2, 3] then begin
            B.FilterGroup(1);
            B.SetRange(Tag, 1, 4);
            B.SetRange(Tag);
            B.SetRange(Flag, true);
            B.FilterGroup(0);
            CopyTo(C, B, Form);
        end else
            CopyTo(C, A, Form);
        if Make in [1, 3] then begin
            A.FilterGroup(1);
            A.SetRange(Flag);
            A.FilterGroup(0);
        end;
        if Make = 2 then begin
            B.FilterGroup(1);
            B.SetRange(Flag);
            B.FilterGroup(0);
        end;
    end;

    local procedure CopyTo(var C: Record "REC FG1 SL Rows"; var S: Record "REC FG1 SL Rows"; Form: Integer)
    var
        R: RecordRef;
    begin
        case Form of
            1: C := S;
            2: C.Copy(S);
            3: C.CopyFilters(S);
            4: begin R.GetTable(S); R.SetTable(C); end;
            5: begin C.FilterGroup(1); C.SetRange(Flag, true); C.FilterGroup(0); end;
        end;
    end;

    procedure TakeBack()
    var
        D: Record "REC FG1 SL Rows";
    begin
        D.FilterGroup(1);
        D.SetRange(Flag);
        D.SetRange(Txt);
        D.FilterGroup(0);
    end;

    procedure Loop(var C: Record "REC FG1 SL Rows"; Opener: Integer; Body: Integer; Before: Integer): Text
    var
        O: Text;
        Move, Rounds : Integer;
        Found: Boolean;
    begin
        case Before of
            2: if C.GetFilters() = '?' then exit('');
            3: if C.FindFirst() then;
        end;
        Move := 1;
        case Opener of
            1: Found := C.FindSet();
            2: Found := C.FindSet(true);
            3: Found := C.Find('-');
            4: begin Found := C.Find('+'); Move := -1; end;
            5: begin Found := C.FindSet(); Move := 2; end;
            6: Found := C.FindFirst();
            7: begin Found := C.FindLast(); Move := -1; end;
            8: begin C.SetCurrentKey(Tag); Found := C.FindSet(); end;
            9: begin C.Ascending(false); Found := C.FindSet(); end;
            10: begin if C.Get(1) then; C.Mark(true); if C.Get(2) then; C.Mark(true); if C.Get(3) then; C.Mark(true); C.MarkedOnly(true); Found := C.FindSet(); end;
            11: begin if C.Get(1) then; Found := true; end;
            12: begin C.Id := 1; Found := C.Find('='); end;
            13: begin C.Id := 2; Found := C.Find('>'); end;
            14: begin C.Id := 2; Found := C.Next() <> 0; end;
        end;
        if not Found then
            exit('none');
        repeat
            Rounds += 1;
            O += Format(C.Id) + ' ';
            case Body of
                2: begin C.Txt := 'm'; C.Modify(); end;
                3: if C.GetFilters() = '?' then exit('');
                4: begin C.SetRange(Tag, 0, 99); end;
            end;
            if Move = 1 then
                Found := C.Next() <> 0
            else
                Found := C.Next(Move) <> 0;
        until not Found or (Rounds > 9);
        exit(O);
    end;

    procedure LoopRef(var R: RecordRef; Opener: Integer; Body: Integer; Before: Integer): Text
    var
        S: Record "REC FG1 SL Rows";
        Id1, Id2, Id3 : RecordId;
        O: Text;
        Move, Rounds : Integer;
        Found: Boolean;
    begin
        S.Id := 1; Id1 := S.RecordId(); S.Id := 2; Id2 := S.RecordId(); S.Id := 3; Id3 := S.RecordId();
        case Before of
            2: if R.GetFilters() = '?' then exit('');
            3: if R.FindFirst() then;
        end;
        Move := 1;
        case Opener of
            1: Found := R.FindSet();
            2: Found := R.FindSet(true);
            3: Found := R.Find('-');
            4: begin Found := R.Find('+'); Move := -1; end;
            5: begin Found := R.FindSet(); Move := 2; end;
            6: Found := R.FindFirst();
            7: begin Found := R.FindLast(); Move := -1; end;
            8: begin R.CurrentKeyIndex(2); Found := R.FindSet(); end;
            9: begin R.Ascending(false); Found := R.FindSet(); end;
            10: begin if R.Get(Id1) then; R.Mark(true); if R.Get(Id2) then; R.Mark(true); if R.Get(Id3) then; R.Mark(true); R.MarkedOnly(true); Found := R.FindSet(); end;
            11: begin if R.Get(Id1) then; Found := true; end;
            12: begin R.Field(1).Value := 1; Found := R.Find('='); end;
            13: begin R.Field(1).Value := 2; Found := R.Find('>'); end;
            14: begin R.Field(1).Value := 2; Found := R.Next() <> 0; end;
        end;
        if not Found then
            exit('none');
        repeat
            Rounds += 1;
            O += Format(R.Field(1).Value()) + ' ';
            case Body of
                2: begin R.Field(4).Value := 'm'; R.Modify(); end;
                3: if R.GetFilters() = '?' then exit('');
                4: begin R.Field(2).SetRange(0, 99); end;
            end;
            if Move = 1 then
                Found := R.Next() <> 0
            else
                Found := R.Next(Move) <> 0;
        until not Found or (Rounds > 9);
        exit(O);
    end;

    // Own is the copy a by-value parameter makes of A, before the filter is taken back.
    procedure LoopByValue(Own: Record "REC FG1 SL Rows"; var A: Record "REC FG1 SL Rows"; Make: Integer; Opener: Integer; Body: Integer; Before: Integer): Text
    begin
        if Make = 1 then
            Unfilter(A);
        exit(Loop(Own, Opener, Body, Before));
    end;

    procedure LoopRefMadeBefore(var A: Record "REC FG1 SL Rows"; Make: Integer; Opener: Integer; Body: Integer; Before: Integer): Text
    var
        R: RecordRef;
    begin
        R.GetTable(A);
        if Make = 1 then
            Unfilter(A);
        exit(LoopRef(R, Opener, Body, Before));
    end;

    procedure Filter(var A: Record "REC FG1 SL Rows")
    begin
        A.FilterGroup(1);
        A.SetRange(Flag, true);
        A.FilterGroup(0);
    end;

    local procedure Unfilter(var A: Record "REC FG1 SL Rows")
    begin
        A.FilterGroup(1);
        A.SetRange(Flag);
        A.FilterGroup(0);
    end;

    procedure LoopTemporary(var C: Record "REC FG1 SL Rows"; Opener: Integer; Body: Integer; Before: Integer): Text
    var
        T: Record "REC FG1 SL Rows" temporary;
        O: Text;
        I, Move, Rounds : Integer;
        Found: Boolean;
    begin
        for I := 1 to 5 do begin
            T.Id := I;
            T.Tag := 6 - I;
            T.Flag := I mod 2 = 0;
            T.Insert();
        end;
        Clear(T);
        T.CopyFilters(C);
        case Before of
            2: if T.GetFilters() = '?' then exit('');
            3: if T.FindFirst() then;
        end;
        Move := 1;
        case Opener of
            1: Found := T.FindSet();
            2: Found := T.FindSet(true);
            3: Found := T.Find('-');
            4: begin Found := T.Find('+'); Move := -1; end;
            5: begin Found := T.FindSet(); Move := 2; end;
            6: Found := T.FindFirst();
            7: begin Found := T.FindLast(); Move := -1; end;
            8: begin T.SetCurrentKey(Tag); Found := T.FindSet(); end;
            9: begin T.Ascending(false); Found := T.FindSet(); end;
            10: begin if T.Get(1) then; T.Mark(true); if T.Get(2) then; T.Mark(true); if T.Get(3) then; T.Mark(true); T.MarkedOnly(true); Found := T.FindSet(); end;
            11: begin if T.Get(1) then; Found := true; end;
            12: begin T.Id := 1; Found := T.Find('='); end;
            13: begin T.Id := 2; Found := T.Find('>'); end;
            14: begin T.Id := 2; Found := T.Next() <> 0; end;
        end;
        if not Found then
            exit('none');
        repeat
            Rounds += 1;
            O += Format(T.Id) + ' ';
            case Body of
                2: begin T.Txt := 'm'; T.Modify(); end;
                3: if T.GetFilters() = '?' then exit('');
                4: begin T.SetRange(Tag, 0, 99); end;
            end;
            if Move = 1 then
                Found := T.Next() <> 0
            else
                Found := T.Next(Move) <> 0;
        until not Found or (Rounds > 9);
        exit(O);
    end;

    // Kind 1: the Record copy. 2: a RecordRef of it (GetTable). 3: a temporary Record with its filters (CopyFilters). 4: a
    // by-value parameter. 5: a RecordRef of the filtered variable. 4 and 5 are made before the filter is taken back (Make 1 or 4).
    procedure Cell(Kind: Integer; Make: Integer; Form: Integer; Opener: Integer; Body: Integer; Before: Integer) O: Text
    var
        A, C : Record "REC FG1 SL Rows";
        R: RecordRef;
    begin
        Seed();
        if Kind in [4, 5] then
            Filter(A)
        else
            MakeCopy(C, Make, Form);
        case Kind of
            1: O := Loop(C, Opener, Body, Before);
            2: begin R.GetTable(C); O := LoopRef(R, Opener, Body, Before); end;
            3: O := LoopTemporary(C, Opener, Body, Before);
            4: O := LoopByValue(A, A, Make, Opener, Body, Before);
            5: O := LoopRefMadeBefore(A, Make, Opener, Body, Before);
        end;
        if Make = 4 then
            TakeBack();
    end;

    procedure ReadCell(Make: Integer; Form: Integer; Which: Integer) O: Text
    var
        C: Record "REC FG1 SL Rows";
    begin
        Seed();
        MakeCopy(C, Make, Form);
        O := OtherRead(C, Which);
        TakeBack();
    end;

    procedure Ids(var C: Record "REC FG1 SL Rows") O: Text
    begin
        if C.FindSet() then
            repeat O += Format(C.Id) + ' '; until C.Next() = 0;
    end;

    procedure StoredRows() O: Text
    var
        D: Record "REC FG1 SL Rows";
    begin
        if D.FindSet() then
            repeat
                O += Format(D.Id) + D.Txt + ' ';
            until D.Next() = 0;
    end;

    procedure OtherRead(var C: Record "REC FG1 SL Rows"; Which: Integer): Text
    var
        D, E : Record "REC FG1 SL Rows";
        Log: Codeunit "REC FG1 SL Log";
        Rep: Report "REC FG1 SL Report";
        O: Text;
    begin
        case Which of
            1: begin O := Format(C.Count()); C.SetRange(Id, 1); exit(O + ' ' + Format(C.IsEmpty(), 0, 9)); end;
            2: begin
                C.FilterGroup(1);
                O := '[' + C.GetFilters() + '] [' + C.GetFilter(Flag) + '] ' + Format(C.HasFilter(), 0, 9);
                C.FilterGroup(0);
                exit(O + ' [' + C.GetFilters() + '] ' + Format(C.HasFilter(), 0, 9));
            end;
            3: begin
                O := C.GetView(false);
                C.FilterGroup(1);
                O += ' / ' + C.GetView(false);
                C.FilterGroup(0);
                exit(O);
            end;
            4: begin C.CalcSums(Tag); exit(Format(C.Tag)); end;
            5: begin C.FilterGroup(2); C.SetRange(Id, 1, 4); C.FilterGroup(0); exit(Format(C.Count())); end;
            6: begin
                C.FilterGroup(1);
                C.SetRange(Txt, '');
                O := '[' + C.GetFilters() + '] ';
                C.FilterGroup(0);
                D.FilterGroup(1);
                O += '[' + D.GetFilters() + '] ';
                D.FilterGroup(0);
                O += Ids(C) + '/ ' + Format(D.Count());
                C.FilterGroup(1);
                C.SetRange(Txt);
                C.FilterGroup(0);
                exit(O + ' / ' + Format(C.Count()));
            end;
            7: begin C.ModifyAll(Txt, 'x'); exit(StoredRows()); end;
            8: begin C.DeleteAll(); exit('left ' + StoredRows()); end;
            9: begin C.FilterGroup(1); C.CopyFilter(Flag, D.Fl); C.FilterGroup(0); exit('[' + D.GetFilters() + ']'); end;
            10: begin C.FilterGroup(1); O := Format(C.Count()); C.FilterGroup(0); exit(O); end;
            11: begin
                C.FilterGroup(1);
                if C.FindSet(true) then
                    repeat
                        O += Format(C.Id) + ' ';
                        C.Txt := 'm';
                        C.Modify();
                    until C.Next() = 0;
                C.FilterGroup(0);
                exit(O);
            end;
            12: begin
                C.SetView('sorting(Tag) order(descending)');
                if C.Find('-') then
                    repeat O += Format(C.Id) + ' '; until C.Next() = 0;
                exit(O);
            end;
            13: begin
                D := C;
                E.CopyFilters(C);
                if D.Find('-') then
                    repeat O += Format(D.Id) + ' '; until D.Next() = 0;
                O += '/ ';
                if E.FindSet(true) then
                    repeat O += Format(E.Id) + ' '; until E.Next() = 0;
                exit(O);
            end;
            14: begin Log.Start(); Commit(); Page.RunModal(Page::"REC FG1 SL Page", C); exit(Log.Seen()); end;
            15: begin Log.Start(); Commit(); Rep.SetTableView(C); Rep.UseRequestPage(false); Rep.Run(); exit(Log.Seen()); end;
            16: begin
                C.Reset();
                if C.Find('-') then
                    repeat O += Format(C.Id) + ' '; until C.Next() = 0;
                exit(O);
            end;
        end;
    end;
}

codeunit 63309 "REC FG1 SL Holder"
{
    SingleInstance = true;

    var
        Held: array[70] of Record "REC FG1 SL Held Rows";
        IsMade: Boolean;

    procedure MakeAll()
    var
        I: Integer;
    begin
        if IsMade then
            exit;
        for I := 1 to 70 do
            if I mod 5 in [1, 2] then
                MakeCopy(Held[I], 1, 2)
            else
                MakeCopy(Held[I], 1, 4);
        IsMade := true;
    end;

    procedure LoopHeld(N: Integer; Opener: Integer; Body: Integer; Before: Integer): Text
    begin
        MakeAll();
        Seed();
        exit(Loop(Held[N], Opener, Body, Before));
    end;

    procedure Seed()
    var
        Sd: Record "REC FG1 SL Held Rows";
        I: Integer;
    begin
        Sd.DeleteAll();
        for I := 1 to 5 do begin
            Sd.Id := I;
            Sd.Tag := 6 - I;
            Sd.Flag := I mod 2 = 0;
            Sd.Txt := '';
            Sd.Insert();
        end;
    end;

    // Make 1: the setter takes the filter back. 2: a second variable changes the filter and takes it back. 3: a second
    // variable changes it, the setter takes it back. 4: nobody takes it back. Form: how the copy is made, in CopyTo; 5 is no
    // copy: the variable sets the same filter itself.
    procedure MakeCopy(var C: Record "REC FG1 SL Held Rows"; Make: Integer; Form: Integer)
    var
        A, B : Record "REC FG1 SL Held Rows";
    begin
        A.FilterGroup(1);
        A.SetRange(Flag, true);
        A.FilterGroup(0);
        if Make in [2, 3] then begin
            B.FilterGroup(1);
            B.SetRange(Tag, 1, 4);
            B.SetRange(Tag);
            B.SetRange(Flag, true);
            B.FilterGroup(0);
            CopyTo(C, B, Form);
        end else
            CopyTo(C, A, Form);
        if Make in [1, 3] then begin
            A.FilterGroup(1);
            A.SetRange(Flag);
            A.FilterGroup(0);
        end;
        if Make = 2 then begin
            B.FilterGroup(1);
            B.SetRange(Flag);
            B.FilterGroup(0);
        end;
    end;

    local procedure CopyTo(var C: Record "REC FG1 SL Held Rows"; var S: Record "REC FG1 SL Held Rows"; Form: Integer)
    var
        R: RecordRef;
    begin
        case Form of
            1: C := S;
            2: C.Copy(S);
            3: C.CopyFilters(S);
            4: begin R.GetTable(S); R.SetTable(C); end;
            5: begin C.FilterGroup(1); C.SetRange(Flag, true); C.FilterGroup(0); end;
        end;
    end;

    procedure TakeBack()
    var
        D: Record "REC FG1 SL Held Rows";
    begin
        D.FilterGroup(1);
        D.SetRange(Flag);
        D.SetRange(Txt);
        D.FilterGroup(0);
    end;

    procedure Loop(var C: Record "REC FG1 SL Held Rows"; Opener: Integer; Body: Integer; Before: Integer): Text
    var
        O: Text;
        Move, Rounds : Integer;
        Found: Boolean;
    begin
        case Before of
            2: if C.GetFilters() = '?' then exit('');
            3: if C.FindFirst() then;
        end;
        Move := 1;
        case Opener of
            1: Found := C.FindSet();
            2: Found := C.FindSet(true);
            3: Found := C.Find('-');
            4: begin Found := C.Find('+'); Move := -1; end;
            5: begin Found := C.FindSet(); Move := 2; end;
            6: Found := C.FindFirst();
            7: begin Found := C.FindLast(); Move := -1; end;
            8: begin C.SetCurrentKey(Tag); Found := C.FindSet(); end;
            9: begin C.Ascending(false); Found := C.FindSet(); end;
            10: begin if C.Get(1) then; C.Mark(true); if C.Get(2) then; C.Mark(true); if C.Get(3) then; C.Mark(true); C.MarkedOnly(true); Found := C.FindSet(); end;
            11: begin if C.Get(1) then; Found := true; end;
            12: begin C.Id := 1; Found := C.Find('='); end;
            13: begin C.Id := 2; Found := C.Find('>'); end;
            14: begin C.Id := 2; Found := C.Next() <> 0; end;
        end;
        if not Found then
            exit('none');
        repeat
            Rounds += 1;
            O += Format(C.Id) + ' ';
            case Body of
                2: begin C.Txt := 'm'; C.Modify(); end;
                3: if C.GetFilters() = '?' then exit('');
                4: begin C.SetRange(Tag, 0, 99); end;
            end;
            if Move = 1 then
                Found := C.Next() <> 0
            else
                Found := C.Next(Move) <> 0;
        until not Found or (Rounds > 9);
        exit(O);
    end;
}

codeunit 63311 "REC FG1 SL First Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Group1_StaleLoop_Held_MakesTheCopies()
    var
        Holder: Codeunit "REC FG1 SL Holder";
    begin
        Holder.MakeAll();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 1, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 1, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 1, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 1, 4, 1) + '; ';
        Observer.Observe('FindSet_BeforeNone', O);
        Observer.Expect('FindSet_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 1, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 1, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 1, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 1, 4, 2) + '; ';
        Observer.Observe('FindSet_BeforeGetFilters', O);
        Observer.Expect('FindSet_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 1, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 1, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 1, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 1, 4, 3) + '; ';
        Observer.Observe('FindSet_BeforeFindFirst', O);
        Observer.Expect('FindSet_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 1, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 1, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 1, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 1, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 1, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 1, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 1, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 1, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 1, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 1, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 1, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 1, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 1, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 1, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 1, 2, 1) + '; ';
        Observer.Observe('FindSet_OtherMakes', O);
        Observer.Expect('FindSet_OtherMakes', 'Live: 2 4 ; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 1, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 1, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 1, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 1, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 1, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 1, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 1, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 1, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 1, 4, 1) + '; ';
        Observer.Observe('FindSet_RecordRef', O);
        Observer.Expect('FindSet_RecordRef', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 1, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 1, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 1, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 1, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 1, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 1, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 1, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 1, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 1, 4, 1) + '; ';
        Observer.Observe('FindSet_Temporary', O);
        Observer.Expect('FindSet_Temporary', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 1, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 1, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 1, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 1, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 1, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 1, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 1, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 1, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 1, 4, 1) + '; ';
        Observer.Observe('FindSet_ByValue', O);
        Observer.Expect('FindSet_ByValue', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSet_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 1, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 1, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 1, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 1, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 1, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 1, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 1, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 1, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 1, 4, 1) + '; ';
        Observer.Observe('FindSet_RefMadeBefore', O);
        Observer.Expect('FindSet_RefMadeBefore', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 2, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 2, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 2, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 2, 4, 1) + '; ';
        Observer.Observe('FindSetTrue_BeforeNone', O);
        Observer.Expect('FindSetTrue_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 2, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 2, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 2, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 2, 4, 2) + '; ';
        Observer.Observe('FindSetTrue_BeforeGetFilters', O);
        Observer.Expect('FindSetTrue_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 2, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 2, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 2, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 2, 4, 3) + '; ';
        Observer.Observe('FindSetTrue_BeforeFindFirst', O);
        Observer.Expect('FindSetTrue_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 2, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 2, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 2, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 2, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 2, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 2, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 2, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 2, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 2, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 2, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 2, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 2, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 2, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 2, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 2, 2, 1) + '; ';
        Observer.Observe('FindSetTrue_OtherMakes', O);
        Observer.Expect('FindSetTrue_OtherMakes', 'Live: 2 4 ; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 2, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 2, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 2, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 2, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 2, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 2, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 2, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 2, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 2, 4, 1) + '; ';
        Observer.Observe('FindSetTrue_RecordRef', O);
        Observer.Expect('FindSetTrue_RecordRef', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 2, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 2, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 2, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 2, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 2, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 2, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 2, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 2, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 2, 4, 1) + '; ';
        Observer.Observe('FindSetTrue_Temporary', O);
        Observer.Expect('FindSetTrue_Temporary', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 2, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 2, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 2, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 2, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 2, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 2, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 2, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 2, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 2, 4, 1) + '; ';
        Observer.Observe('FindSetTrue_ByValue', O);
        Observer.Expect('FindSetTrue_ByValue', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindSetTrue_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 2, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 2, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 2, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 2, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 2, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 2, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 2, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 2, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 2, 4, 1) + '; ';
        Observer.Observe('FindSetTrue_RefMadeBefore', O);
        Observer.Expect('FindSetTrue_RefMadeBefore', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 3, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 3, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 3, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 3, 4, 1) + '; ';
        Observer.Observe('FindMinus_BeforeNone', O);
        Observer.Expect('FindMinus_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 3, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 3, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 3, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 3, 4, 2) + '; ';
        Observer.Observe('FindMinus_BeforeGetFilters', O);
        Observer.Expect('FindMinus_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 3, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 3, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 3, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 3, 4, 3) + '; ';
        Observer.Observe('FindMinus_BeforeFindFirst', O);
        Observer.Expect('FindMinus_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 3, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 3, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 3, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 3, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 3, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 3, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 3, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 3, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 3, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 3, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 3, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 3, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 3, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 3, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 3, 2, 1) + '; ';
        Observer.Observe('FindMinus_OtherMakes', O);
        Observer.Expect('FindMinus_OtherMakes', 'Live: 2 4 ; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 3, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 3, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 3, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 3, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 3, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 3, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 3, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 3, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 3, 4, 1) + '; ';
        Observer.Observe('FindMinus_RecordRef', O);
        Observer.Expect('FindMinus_RecordRef', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 3, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 3, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 3, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 3, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 3, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 3, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 3, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 3, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 3, 4, 1) + '; ';
        Observer.Observe('FindMinus_Temporary', O);
        Observer.Expect('FindMinus_Temporary', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 3, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 3, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 3, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 3, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 3, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 3, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 3, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 3, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 3, 4, 1) + '; ';
        Observer.Observe('FindMinus_ByValue', O);
        Observer.Expect('FindMinus_ByValue', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindMinus_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 3, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 3, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 3, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 3, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 3, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 3, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 3, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 3, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 3, 4, 1) + '; ';
        Observer.Observe('FindMinus_RefMadeBefore', O);
        Observer.Expect('FindMinus_RefMadeBefore', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 4, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 4, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 4, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 4, 4, 1) + '; ';
        Observer.Observe('FindPlus_BeforeNone', O);
        Observer.Expect('FindPlus_BeforeNone', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 4, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 4, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 4, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 4, 4, 2) + '; ';
        Observer.Observe('FindPlus_BeforeGetFilters', O);
        Observer.Expect('FindPlus_BeforeGetFilters', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 4, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 4, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 4, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 4, 4, 3) + '; ';
        Observer.Observe('FindPlus_BeforeFindFirst', O);
        Observer.Expect('FindPlus_BeforeFindFirst', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 4, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 4, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 4, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 4, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 4, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 4, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 4, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 4, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 4, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 4, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 4, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 4, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 4, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 4, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 4, 2, 1) + '; ';
        Observer.Observe('FindPlus_OtherMakes', O);
        Observer.Expect('FindPlus_OtherMakes', 'Live: 4 2 ; Setter Assign: 5 4 3 2 1 ; Setter Copy: 5 4 3 2 1 ; Setter CopyFilters: 5 4 3 2 1 ; Setter SameFilter: 5 4 3 2 1 ; Second Assign: 5 4 3 2 1 ; Second Copy: 5 4 3 2 1 ; Second CopyFilters: 5 4 3 2 1 ; Second SetTable: 5 4 3 2 1 ; Second SameFilter: 5 4 3 2 1 ; SecondThenSetter Assign: 5 4 3 2 1 ; SecondThenSetter Copy: 5 4 3 2 1 ; SecondThenSetter CopyFilters: 5 4 3 2 1 ; SecondThenSetter SetTable: 5 4 3 2 1 ; SecondThenSetter SameFilter: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 4, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 4, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 4, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 4, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 4, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 4, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 4, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 4, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 4, 4, 1) + '; ';
        Observer.Observe('FindPlus_RecordRef', O);
        Observer.Expect('FindPlus_RecordRef', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 4, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 4, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 4, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 4, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 4, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 4, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 4, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 4, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 4, 4, 1) + '; ';
        Observer.Observe('FindPlus_Temporary', O);
        Observer.Expect('FindPlus_Temporary', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 4, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 4, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 4, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 4, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 4, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 4, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 4, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 4, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 4, 4, 1) + '; ';
        Observer.Observe('FindPlus_ByValue', O);
        Observer.Expect('FindPlus_ByValue', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindPlus_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 4, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 4, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 4, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 4, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 4, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 4, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 4, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 4, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 4, 4, 1) + '; ';
        Observer.Observe('FindPlus_RefMadeBefore', O);
        Observer.Expect('FindPlus_RefMadeBefore', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 5, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 5, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 5, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 5, 4, 1) + '; ';
        Observer.Observe('NextTwo_BeforeNone', O);
        Observer.Expect('NextTwo_BeforeNone', 'Nothing: 1 3 5 ; Modify: 1 3 5 ; GetFilters: 1 3 5 ; SetRange: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 5, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 5, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 5, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 5, 4, 2) + '; ';
        Observer.Observe('NextTwo_BeforeGetFilters', O);
        Observer.Expect('NextTwo_BeforeGetFilters', 'Nothing: 1 3 5 ; Modify: 1 3 5 ; GetFilters: 1 3 5 ; SetRange: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 5, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 5, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 5, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 5, 4, 3) + '; ';
        Observer.Observe('NextTwo_BeforeFindFirst', O);
        Observer.Expect('NextTwo_BeforeFindFirst', 'Nothing: 1 3 5 ; Modify: 1 3 5 ; GetFilters: 1 3 5 ; SetRange: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 5, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 5, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 5, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 5, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 5, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 5, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 5, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 5, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 5, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 5, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 5, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 5, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 5, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 5, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 5, 2, 1) + '; ';
        Observer.Observe('NextTwo_OtherMakes', O);
        Observer.Expect('NextTwo_OtherMakes', 'Live: 2 4 ; Setter Assign: 1 3 5 ; Setter Copy: 1 3 5 ; Setter CopyFilters: 1 3 5 ; Setter SameFilter: 1 3 5 ; Second Assign: 1 3 5 ; Second Copy: 1 3 5 ; Second CopyFilters: 1 3 5 ; Second SetTable: 1 3 5 ; Second SameFilter: 1 3 5 ; SecondThenSetter Assign: 1 3 5 ; SecondThenSetter Copy: 1 3 5 ; SecondThenSetter CopyFilters: 1 3 5 ; SecondThenSetter SetTable: 1 3 5 ; SecondThenSetter SameFilter: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 5, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 5, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 5, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 5, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 5, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 5, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 5, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 5, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 5, 4, 1) + '; ';
        Observer.Observe('NextTwo_RecordRef', O);
        Observer.Expect('NextTwo_RecordRef', 'Live: 2 4 ; Nothing None: 1 3 5 ; Nothing GetFilters: 1 3 5 ; Nothing FindFirst: 1 3 5 ; Modify None: 1 3 5 ; Modify GetFilters: 1 3 5 ; Modify FindFirst: 1 3 5 ; GetFilters None: 1 3 5 ; SetRange None: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 5, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 5, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 5, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 5, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 5, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 5, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 5, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 5, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 5, 4, 1) + '; ';
        Observer.Observe('NextTwo_Temporary', O);
        Observer.Expect('NextTwo_Temporary', 'Live: 2 4 ; Nothing None: 1 3 5 ; Nothing GetFilters: 1 3 5 ; Nothing FindFirst: 1 3 5 ; Modify None: 1 3 5 ; Modify GetFilters: 1 3 5 ; Modify FindFirst: 1 3 5 ; GetFilters None: 1 3 5 ; SetRange None: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 5, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 5, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 5, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 5, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 5, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 5, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 5, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 5, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 5, 4, 1) + '; ';
        Observer.Observe('NextTwo_ByValue', O);
        Observer.Expect('NextTwo_ByValue', 'Live: 2 4 ; Nothing None: 1 3 5 ; Nothing GetFilters: 1 3 5 ; Nothing FindFirst: 1 3 5 ; Modify None: 1 3 5 ; Modify GetFilters: 1 3 5 ; Modify FindFirst: 1 3 5 ; GetFilters None: 1 3 5 ; SetRange None: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextTwo_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 5, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 5, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 5, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 5, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 5, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 5, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 5, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 5, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 5, 4, 1) + '; ';
        Observer.Observe('NextTwo_RefMadeBefore', O);
        Observer.Expect('NextTwo_RefMadeBefore', 'Live: 2 4 ; Nothing None: 1 3 5 ; Nothing GetFilters: 1 3 5 ; Nothing FindFirst: 1 3 5 ; Modify None: 1 3 5 ; Modify GetFilters: 1 3 5 ; Modify FindFirst: 1 3 5 ; GetFilters None: 1 3 5 ; SetRange None: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 6, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 6, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 6, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 6, 4, 1) + '; ';
        Observer.Observe('FindFirst_BeforeNone', O);
        Observer.Expect('FindFirst_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 6, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 6, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 6, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 6, 4, 2) + '; ';
        Observer.Observe('FindFirst_BeforeGetFilters', O);
        Observer.Expect('FindFirst_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 6, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 6, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 6, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 6, 4, 3) + '; ';
        Observer.Observe('FindFirst_BeforeFindFirst', O);
        Observer.Expect('FindFirst_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 6, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 6, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 6, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 6, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 6, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 6, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 6, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 6, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 6, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 6, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 6, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 6, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 6, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 6, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 6, 2, 1) + '; ';
        Observer.Observe('FindFirst_OtherMakes', O);
        Observer.Expect('FindFirst_OtherMakes', 'Live: 2 4 ; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 6, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 6, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 6, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 6, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 6, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 6, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 6, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 6, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 6, 4, 1) + '; ';
        Observer.Observe('FindFirst_RecordRef', O);
        Observer.Expect('FindFirst_RecordRef', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 6, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 6, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 6, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 6, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 6, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 6, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 6, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 6, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 6, 4, 1) + '; ';
        Observer.Observe('FindFirst_Temporary', O);
        Observer.Expect('FindFirst_Temporary', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 6, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 6, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 6, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 6, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 6, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 6, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 6, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 6, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 6, 4, 1) + '; ';
        Observer.Observe('FindFirst_ByValue', O);
        Observer.Expect('FindFirst_ByValue', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindFirst_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 6, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 6, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 6, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 6, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 6, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 6, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 6, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 6, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 6, 4, 1) + '; ';
        Observer.Observe('FindFirst_RefMadeBefore', O);
        Observer.Expect('FindFirst_RefMadeBefore', 'Live: 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 7, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 7, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 7, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 7, 4, 1) + '; ';
        Observer.Observe('FindLast_BeforeNone', O);
        Observer.Expect('FindLast_BeforeNone', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 7, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 7, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 7, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 7, 4, 2) + '; ';
        Observer.Observe('FindLast_BeforeGetFilters', O);
        Observer.Expect('FindLast_BeforeGetFilters', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 7, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 7, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 7, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 7, 4, 3) + '; ';
        Observer.Observe('FindLast_BeforeFindFirst', O);
        Observer.Expect('FindLast_BeforeFindFirst', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 7, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 7, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 7, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 7, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 7, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 7, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 7, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 7, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 7, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 7, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 7, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 7, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 7, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 7, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 7, 2, 1) + '; ';
        Observer.Observe('FindLast_OtherMakes', O);
        Observer.Expect('FindLast_OtherMakes', 'Live: 4 2 ; Setter Assign: 5 4 3 2 1 ; Setter Copy: 5 4 3 2 1 ; Setter CopyFilters: 5 4 3 2 1 ; Setter SameFilter: 5 4 3 2 1 ; Second Assign: 5 4 3 2 1 ; Second Copy: 5 4 3 2 1 ; Second CopyFilters: 5 4 3 2 1 ; Second SetTable: 5 4 3 2 1 ; Second SameFilter: 5 4 3 2 1 ; SecondThenSetter Assign: 5 4 3 2 1 ; SecondThenSetter Copy: 5 4 3 2 1 ; SecondThenSetter CopyFilters: 5 4 3 2 1 ; SecondThenSetter SetTable: 5 4 3 2 1 ; SecondThenSetter SameFilter: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 7, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 7, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 7, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 7, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 7, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 7, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 7, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 7, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 7, 4, 1) + '; ';
        Observer.Observe('FindLast_RecordRef', O);
        Observer.Expect('FindLast_RecordRef', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 7, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 7, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 7, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 7, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 7, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 7, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 7, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 7, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 7, 4, 1) + '; ';
        Observer.Observe('FindLast_Temporary', O);
        Observer.Expect('FindLast_Temporary', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 7, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 7, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 7, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 7, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 7, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 7, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 7, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 7, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 7, 4, 1) + '; ';
        Observer.Observe('FindLast_ByValue', O);
        Observer.Expect('FindLast_ByValue', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindLast_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 7, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 7, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 7, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 7, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 7, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 7, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 7, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 7, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 7, 4, 1) + '; ';
        Observer.Observe('FindLast_RefMadeBefore', O);
        Observer.Expect('FindLast_RefMadeBefore', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 8, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 8, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 8, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 8, 4, 1) + '; ';
        Observer.Observe('CurrentKey_BeforeNone', O);
        Observer.Expect('CurrentKey_BeforeNone', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 8, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 8, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 8, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 8, 4, 2) + '; ';
        Observer.Observe('CurrentKey_BeforeGetFilters', O);
        Observer.Expect('CurrentKey_BeforeGetFilters', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 8, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 8, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 8, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 8, 4, 3) + '; ';
        Observer.Observe('CurrentKey_BeforeFindFirst', O);
        Observer.Expect('CurrentKey_BeforeFindFirst', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 8, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 8, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 8, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 8, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 8, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 8, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 8, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 8, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 8, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 8, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 8, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 8, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 8, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 8, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 8, 2, 1) + '; ';
        Observer.Observe('CurrentKey_OtherMakes', O);
        Observer.Expect('CurrentKey_OtherMakes', 'Live: 4 2 ; Setter Assign: 5 4 3 2 1 ; Setter Copy: 5 4 3 2 1 ; Setter CopyFilters: 5 4 3 2 1 ; Setter SameFilter: 5 4 3 2 1 ; Second Assign: 5 4 3 2 1 ; Second Copy: 5 4 3 2 1 ; Second CopyFilters: 5 4 3 2 1 ; Second SetTable: 5 4 3 2 1 ; Second SameFilter: 5 4 3 2 1 ; SecondThenSetter Assign: 5 4 3 2 1 ; SecondThenSetter Copy: 5 4 3 2 1 ; SecondThenSetter CopyFilters: 5 4 3 2 1 ; SecondThenSetter SetTable: 5 4 3 2 1 ; SecondThenSetter SameFilter: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 8, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 8, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 8, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 8, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 8, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 8, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 8, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 8, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 8, 4, 1) + '; ';
        Observer.Observe('CurrentKey_RecordRef', O);
        Observer.Expect('CurrentKey_RecordRef', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 8, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 8, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 8, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 8, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 8, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 8, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 8, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 8, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 8, 4, 1) + '; ';
        Observer.Observe('CurrentKey_Temporary', O);
        Observer.Expect('CurrentKey_Temporary', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 8, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 8, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 8, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 8, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 8, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 8, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 8, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 8, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 8, 4, 1) + '; ';
        Observer.Observe('CurrentKey_ByValue', O);
        Observer.Expect('CurrentKey_ByValue', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_CurrentKey_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 8, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 8, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 8, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 8, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 8, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 8, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 8, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 8, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 8, 4, 1) + '; ';
        Observer.Observe('CurrentKey_RefMadeBefore', O);
        Observer.Expect('CurrentKey_RefMadeBefore', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 9, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 9, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 9, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 9, 4, 1) + '; ';
        Observer.Observe('Descending_BeforeNone', O);
        Observer.Expect('Descending_BeforeNone', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 9, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 9, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 9, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 9, 4, 2) + '; ';
        Observer.Observe('Descending_BeforeGetFilters', O);
        Observer.Expect('Descending_BeforeGetFilters', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 9, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 9, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 9, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 9, 4, 3) + '; ';
        Observer.Observe('Descending_BeforeFindFirst', O);
        Observer.Expect('Descending_BeforeFindFirst', 'Nothing: 5 4 3 2 1 ; Modify: 5 4 3 2 1 ; GetFilters: 5 4 3 2 1 ; SetRange: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 9, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 9, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 9, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 9, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 9, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 9, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 9, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 9, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 9, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 9, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 9, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 9, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 9, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 9, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 9, 2, 1) + '; ';
        Observer.Observe('Descending_OtherMakes', O);
        Observer.Expect('Descending_OtherMakes', 'Live: 4 2 ; Setter Assign: 5 4 3 2 1 ; Setter Copy: 5 4 3 2 1 ; Setter CopyFilters: 5 4 3 2 1 ; Setter SameFilter: 5 4 3 2 1 ; Second Assign: 5 4 3 2 1 ; Second Copy: 5 4 3 2 1 ; Second CopyFilters: 5 4 3 2 1 ; Second SetTable: 5 4 3 2 1 ; Second SameFilter: 5 4 3 2 1 ; SecondThenSetter Assign: 5 4 3 2 1 ; SecondThenSetter Copy: 5 4 3 2 1 ; SecondThenSetter CopyFilters: 5 4 3 2 1 ; SecondThenSetter SetTable: 5 4 3 2 1 ; SecondThenSetter SameFilter: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 9, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 9, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 9, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 9, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 9, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 9, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 9, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 9, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 9, 4, 1) + '; ';
        Observer.Observe('Descending_RecordRef', O);
        Observer.Expect('Descending_RecordRef', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 9, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 9, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 9, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 9, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 9, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 9, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 9, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 9, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 9, 4, 1) + '; ';
        Observer.Observe('Descending_Temporary', O);
        Observer.Expect('Descending_Temporary', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 9, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 9, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 9, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 9, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 9, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 9, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 9, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 9, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 9, 4, 1) + '; ';
        Observer.Observe('Descending_ByValue', O);
        Observer.Expect('Descending_ByValue', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Descending_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 9, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 9, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 9, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 9, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 9, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 9, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 9, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 9, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 9, 4, 1) + '; ';
        Observer.Observe('Descending_RefMadeBefore', O);
        Observer.Expect('Descending_RefMadeBefore', 'Live: 4 2 ; Nothing None: 5 4 3 2 1 ; Nothing GetFilters: 5 4 3 2 1 ; Nothing FindFirst: 5 4 3 2 1 ; Modify None: 5 4 3 2 1 ; Modify GetFilters: 5 4 3 2 1 ; Modify FindFirst: 5 4 3 2 1 ; GetFilters None: 5 4 3 2 1 ; SetRange None: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 10, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 10, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 10, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 10, 4, 1) + '; ';
        Observer.Observe('MarkedOnly_BeforeNone', O);
        Observer.Expect('MarkedOnly_BeforeNone', 'Nothing: 1 2 3 ; Modify: 1 2 3 ; GetFilters: 1 2 3 ; SetRange: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 10, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 10, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 10, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 10, 4, 2) + '; ';
        Observer.Observe('MarkedOnly_BeforeGetFilters', O);
        Observer.Expect('MarkedOnly_BeforeGetFilters', 'Nothing: 1 2 3 ; Modify: 1 2 3 ; GetFilters: 1 2 3 ; SetRange: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 10, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 10, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 10, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 10, 4, 3) + '; ';
        Observer.Observe('MarkedOnly_BeforeFindFirst', O);
        Observer.Expect('MarkedOnly_BeforeFindFirst', 'Nothing: 1 2 3 ; Modify: 1 2 3 ; GetFilters: 1 2 3 ; SetRange: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 10, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 10, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 10, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 10, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 10, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 10, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 10, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 10, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 10, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 10, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 10, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 10, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 10, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 10, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 10, 2, 1) + '; ';
        Observer.Observe('MarkedOnly_OtherMakes', O);
        Observer.Expect('MarkedOnly_OtherMakes', 'Live: 2 ; Setter Assign: 1 2 3 ; Setter Copy: 1 2 3 ; Setter CopyFilters: 1 2 3 ; Setter SameFilter: 1 2 3 ; Second Assign: 1 2 3 ; Second Copy: 1 2 3 ; Second CopyFilters: 1 2 3 ; Second SetTable: 1 2 3 ; Second SameFilter: 1 2 3 ; SecondThenSetter Assign: 1 2 3 ; SecondThenSetter Copy: 1 2 3 ; SecondThenSetter CopyFilters: 1 2 3 ; SecondThenSetter SetTable: 1 2 3 ; SecondThenSetter SameFilter: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 10, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 10, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 10, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 10, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 10, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 10, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 10, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 10, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 10, 4, 1) + '; ';
        Observer.Observe('MarkedOnly_RecordRef', O);
        Observer.Expect('MarkedOnly_RecordRef', 'Live: 2 ; Nothing None: 1 2 3 ; Nothing GetFilters: 1 2 3 ; Nothing FindFirst: 1 2 3 ; Modify None: 1 2 3 ; Modify GetFilters: 1 2 3 ; Modify FindFirst: 1 2 3 ; GetFilters None: 1 2 3 ; SetRange None: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 10, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 10, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 10, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 10, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 10, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 10, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 10, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 10, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 10, 4, 1) + '; ';
        Observer.Observe('MarkedOnly_Temporary', O);
        Observer.Expect('MarkedOnly_Temporary', 'Live: 2 ; Nothing None: 1 2 3 ; Nothing GetFilters: 1 2 3 ; Nothing FindFirst: 1 2 3 ; Modify None: 1 2 3 ; Modify GetFilters: 1 2 3 ; Modify FindFirst: 1 2 3 ; GetFilters None: 1 2 3 ; SetRange None: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 10, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 10, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 10, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 10, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 10, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 10, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 10, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 10, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 10, 4, 1) + '; ';
        Observer.Observe('MarkedOnly_ByValue', O);
        Observer.Expect('MarkedOnly_ByValue', 'Live: 2 ; Nothing None: 1 2 3 ; Nothing GetFilters: 1 2 3 ; Nothing FindFirst: 1 2 3 ; Modify None: 1 2 3 ; Modify GetFilters: 1 2 3 ; Modify FindFirst: 1 2 3 ; GetFilters None: 1 2 3 ; SetRange None: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_MarkedOnly_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 10, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 10, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 10, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 10, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 10, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 10, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 10, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 10, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 10, 4, 1) + '; ';
        Observer.Observe('MarkedOnly_RefMadeBefore', O);
        Observer.Expect('MarkedOnly_RefMadeBefore', 'Live: 2 ; Nothing None: 1 2 3 ; Nothing GetFilters: 1 2 3 ; Nothing FindFirst: 1 2 3 ; Modify None: 1 2 3 ; Modify GetFilters: 1 2 3 ; Modify FindFirst: 1 2 3 ; GetFilters None: 1 2 3 ; SetRange None: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 11, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 11, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 11, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 11, 4, 1) + '; ';
        Observer.Observe('Get_BeforeNone', O);
        Observer.Expect('Get_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 11, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 11, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 11, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 11, 4, 2) + '; ';
        Observer.Observe('Get_BeforeGetFilters', O);
        Observer.Expect('Get_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 11, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 11, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 11, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 11, 4, 3) + '; ';
        Observer.Observe('Get_BeforeFindFirst', O);
        Observer.Expect('Get_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 11, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 11, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 11, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 11, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 11, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 11, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 11, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 11, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 11, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 11, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 11, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 11, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 11, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 11, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 11, 2, 1) + '; ';
        Observer.Observe('Get_OtherMakes', O);
        Observer.Expect('Get_OtherMakes', 'Live: 1 2 4 ; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 11, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 11, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 11, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 11, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 11, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 11, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 11, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 11, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 11, 4, 1) + '; ';
        Observer.Observe('Get_RecordRef', O);
        Observer.Expect('Get_RecordRef', 'Live: 1 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 11, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 11, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 11, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 11, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 11, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 11, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 11, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 11, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 11, 4, 1) + '; ';
        Observer.Observe('Get_Temporary', O);
        Observer.Expect('Get_Temporary', 'Live: 1 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 11, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 11, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 11, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 11, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 11, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 11, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 11, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 11, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 11, 4, 1) + '; ';
        Observer.Observe('Get_ByValue', O);
        Observer.Expect('Get_ByValue', 'Live: 1 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Get_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 11, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 11, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 11, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 11, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 11, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 11, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 11, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 11, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 11, 4, 1) + '; ';
        Observer.Observe('Get_RefMadeBefore', O);
        Observer.Expect('Get_RefMadeBefore', 'Live: 1 2 4 ; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 12, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 12, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 12, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 12, 4, 1) + '; ';
        Observer.Observe('FindEqual_BeforeNone', O);
        Observer.Expect('FindEqual_BeforeNone', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 12, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 12, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 12, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 12, 4, 2) + '; ';
        Observer.Observe('FindEqual_BeforeGetFilters', O);
        Observer.Expect('FindEqual_BeforeGetFilters', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 12, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 12, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 12, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 12, 4, 3) + '; ';
        Observer.Observe('FindEqual_BeforeFindFirst', O);
        Observer.Expect('FindEqual_BeforeFindFirst', 'Nothing: 1 2 3 4 5 ; Modify: 1 2 3 4 5 ; GetFilters: 1 2 3 4 5 ; SetRange: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 12, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 12, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 12, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 12, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 12, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 12, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 12, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 12, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 12, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 12, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 12, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 12, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 12, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 12, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 12, 2, 1) + '; ';
        Observer.Observe('FindEqual_OtherMakes', O);
        Observer.Expect('FindEqual_OtherMakes', 'Live: none; Setter Assign: 1 2 3 4 5 ; Setter Copy: 1 2 3 4 5 ; Setter CopyFilters: 1 2 3 4 5 ; Setter SameFilter: 1 2 3 4 5 ; Second Assign: 1 2 3 4 5 ; Second Copy: 1 2 3 4 5 ; Second CopyFilters: 1 2 3 4 5 ; Second SetTable: 1 2 3 4 5 ; Second SameFilter: 1 2 3 4 5 ; SecondThenSetter Assign: 1 2 3 4 5 ; SecondThenSetter Copy: 1 2 3 4 5 ; SecondThenSetter CopyFilters: 1 2 3 4 5 ; SecondThenSetter SetTable: 1 2 3 4 5 ; SecondThenSetter SameFilter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 12, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 12, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 12, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 12, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 12, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 12, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 12, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 12, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 12, 4, 1) + '; ';
        Observer.Observe('FindEqual_RecordRef', O);
        Observer.Expect('FindEqual_RecordRef', 'Live: none; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 12, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 12, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 12, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 12, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 12, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 12, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 12, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 12, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 12, 4, 1) + '; ';
        Observer.Observe('FindEqual_Temporary', O);
        Observer.Expect('FindEqual_Temporary', 'Live: none; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 12, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 12, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 12, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 12, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 12, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 12, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 12, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 12, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 12, 4, 1) + '; ';
        Observer.Observe('FindEqual_ByValue', O);
        Observer.Expect('FindEqual_ByValue', 'Live: none; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindEqual_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 12, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 12, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 12, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 12, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 12, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 12, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 12, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 12, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 12, 4, 1) + '; ';
        Observer.Observe('FindEqual_RefMadeBefore', O);
        Observer.Expect('FindEqual_RefMadeBefore', 'Live: none; Nothing None: 1 2 3 4 5 ; Nothing GetFilters: 1 2 3 4 5 ; Nothing FindFirst: 1 2 3 4 5 ; Modify None: 1 2 3 4 5 ; Modify GetFilters: 1 2 3 4 5 ; Modify FindFirst: 1 2 3 4 5 ; GetFilters None: 1 2 3 4 5 ; SetRange None: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 13, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 13, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 13, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 13, 4, 1) + '; ';
        Observer.Observe('FindGreater_BeforeNone', O);
        Observer.Expect('FindGreater_BeforeNone', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 13, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 13, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 13, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 13, 4, 2) + '; ';
        Observer.Observe('FindGreater_BeforeGetFilters', O);
        Observer.Expect('FindGreater_BeforeGetFilters', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 13, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 13, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 13, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 13, 4, 3) + '; ';
        Observer.Observe('FindGreater_BeforeFindFirst', O);
        Observer.Expect('FindGreater_BeforeFindFirst', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 13, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 13, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 13, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 13, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 13, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 13, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 13, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 13, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 13, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 13, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 13, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 13, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 13, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 13, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 13, 2, 1) + '; ';
        Observer.Observe('FindGreater_OtherMakes', O);
        Observer.Expect('FindGreater_OtherMakes', 'Live: 4 ; Setter Assign: 3 4 5 ; Setter Copy: 3 4 5 ; Setter CopyFilters: 3 4 5 ; Setter SameFilter: 3 4 5 ; Second Assign: 3 4 5 ; Second Copy: 3 4 5 ; Second CopyFilters: 3 4 5 ; Second SetTable: 3 4 5 ; Second SameFilter: 3 4 5 ; SecondThenSetter Assign: 3 4 5 ; SecondThenSetter Copy: 3 4 5 ; SecondThenSetter CopyFilters: 3 4 5 ; SecondThenSetter SetTable: 3 4 5 ; SecondThenSetter SameFilter: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 13, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 13, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 13, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 13, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 13, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 13, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 13, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 13, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 13, 4, 1) + '; ';
        Observer.Observe('FindGreater_RecordRef', O);
        Observer.Expect('FindGreater_RecordRef', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 13, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 13, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 13, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 13, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 13, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 13, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 13, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 13, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 13, 4, 1) + '; ';
        Observer.Observe('FindGreater_Temporary', O);
        Observer.Expect('FindGreater_Temporary', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 13, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 13, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 13, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 13, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 13, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 13, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 13, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 13, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 13, 4, 1) + '; ';
        Observer.Observe('FindGreater_ByValue', O);
        Observer.Expect('FindGreater_ByValue', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_FindGreater_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 13, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 13, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 13, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 13, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 13, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 13, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 13, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 13, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 13, 4, 1) + '; ';
        Observer.Observe('FindGreater_RefMadeBefore', O);
        Observer.Expect('FindGreater_RefMadeBefore', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_BeforeNone()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 14, 1, 1) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 14, 2, 1) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 14, 3, 1) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 14, 4, 1) + '; ';
        Observer.Observe('NextOnly_BeforeNone', O);
        Observer.Expect('NextOnly_BeforeNone', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_BeforeGetFilters()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 14, 1, 2) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 14, 2, 2) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 14, 3, 2) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 14, 4, 2) + '; ';
        Observer.Observe('NextOnly_BeforeGetFilters', O);
        Observer.Expect('NextOnly_BeforeGetFilters', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_BeforeFindFirst()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Nothing: ' + Lib.Cell(1, 1, 4, 14, 1, 3) + '; ';
        O += 'Modify: ' + Lib.Cell(1, 1, 4, 14, 2, 3) + '; ';
        O += 'GetFilters: ' + Lib.Cell(1, 1, 4, 14, 3, 3) + '; ';
        O += 'SetRange: ' + Lib.Cell(1, 1, 4, 14, 4, 3) + '; ';
        Observer.Observe('NextOnly_BeforeFindFirst', O);
        Observer.Expect('NextOnly_BeforeFindFirst', 'Nothing: 3 4 5 ; Modify: 3 4 5 ; GetFilters: 3 4 5 ; SetRange: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_OtherMakes()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(1, 4, 4, 14, 1, 1) + '; ';
        O += 'Setter Assign: ' + Lib.Cell(1, 1, 1, 14, 2, 1) + '; ';
        O += 'Setter Copy: ' + Lib.Cell(1, 1, 2, 14, 2, 1) + '; ';
        O += 'Setter CopyFilters: ' + Lib.Cell(1, 1, 3, 14, 2, 1) + '; ';
        O += 'Setter SameFilter: ' + Lib.Cell(1, 1, 5, 14, 2, 1) + '; ';
        O += 'Second Assign: ' + Lib.Cell(1, 2, 1, 14, 2, 1) + '; ';
        O += 'Second Copy: ' + Lib.Cell(1, 2, 2, 14, 2, 1) + '; ';
        O += 'Second CopyFilters: ' + Lib.Cell(1, 2, 3, 14, 2, 1) + '; ';
        O += 'Second SetTable: ' + Lib.Cell(1, 2, 4, 14, 2, 1) + '; ';
        O += 'Second SameFilter: ' + Lib.Cell(1, 2, 5, 14, 2, 1) + '; ';
        O += 'SecondThenSetter Assign: ' + Lib.Cell(1, 3, 1, 14, 2, 1) + '; ';
        O += 'SecondThenSetter Copy: ' + Lib.Cell(1, 3, 2, 14, 2, 1) + '; ';
        O += 'SecondThenSetter CopyFilters: ' + Lib.Cell(1, 3, 3, 14, 2, 1) + '; ';
        O += 'SecondThenSetter SetTable: ' + Lib.Cell(1, 3, 4, 14, 2, 1) + '; ';
        O += 'SecondThenSetter SameFilter: ' + Lib.Cell(1, 3, 5, 14, 2, 1) + '; ';
        Observer.Observe('NextOnly_OtherMakes', O);
        Observer.Expect('NextOnly_OtherMakes', 'Live: 4 ; Setter Assign: 3 4 5 ; Setter Copy: 3 4 5 ; Setter CopyFilters: 3 4 5 ; Setter SameFilter: 3 4 5 ; Second Assign: 3 4 5 ; Second Copy: 3 4 5 ; Second CopyFilters: 3 4 5 ; Second SetTable: 3 4 5 ; Second SameFilter: 3 4 5 ; SecondThenSetter Assign: 3 4 5 ; SecondThenSetter Copy: 3 4 5 ; SecondThenSetter CopyFilters: 3 4 5 ; SecondThenSetter SetTable: 3 4 5 ; SecondThenSetter SameFilter: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_RecordRef()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(2, 4, 4, 14, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(2, 1, 4, 14, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(2, 1, 4, 14, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(2, 1, 4, 14, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(2, 1, 4, 14, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(2, 1, 4, 14, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(2, 1, 4, 14, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(2, 1, 4, 14, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(2, 1, 4, 14, 4, 1) + '; ';
        Observer.Observe('NextOnly_RecordRef', O);
        Observer.Expect('NextOnly_RecordRef', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_Temporary()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(3, 4, 4, 14, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(3, 1, 4, 14, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(3, 1, 4, 14, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(3, 1, 4, 14, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(3, 1, 4, 14, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(3, 1, 4, 14, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(3, 1, 4, 14, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(3, 1, 4, 14, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(3, 1, 4, 14, 4, 1) + '; ';
        Observer.Observe('NextOnly_Temporary', O);
        Observer.Expect('NextOnly_Temporary', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_ByValue()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(4, 4, 4, 14, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(4, 1, 4, 14, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(4, 1, 4, 14, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(4, 1, 4, 14, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(4, 1, 4, 14, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(4, 1, 4, 14, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(4, 1, 4, 14, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(4, 1, 4, 14, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(4, 1, 4, 14, 4, 1) + '; ';
        Observer.Observe('NextOnly_ByValue', O);
        Observer.Expect('NextOnly_ByValue', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextOnly_RefMadeBefore()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.Cell(5, 4, 4, 14, 1, 1) + '; ';
        O += 'Nothing None: ' + Lib.Cell(5, 1, 4, 14, 1, 1) + '; ';
        O += 'Nothing GetFilters: ' + Lib.Cell(5, 1, 4, 14, 1, 2) + '; ';
        O += 'Nothing FindFirst: ' + Lib.Cell(5, 1, 4, 14, 1, 3) + '; ';
        O += 'Modify None: ' + Lib.Cell(5, 1, 4, 14, 2, 1) + '; ';
        O += 'Modify GetFilters: ' + Lib.Cell(5, 1, 4, 14, 2, 2) + '; ';
        O += 'Modify FindFirst: ' + Lib.Cell(5, 1, 4, 14, 2, 3) + '; ';
        O += 'GetFilters None: ' + Lib.Cell(5, 1, 4, 14, 3, 1) + '; ';
        O += 'SetRange None: ' + Lib.Cell(5, 1, 4, 14, 4, 1) + '; ';
        Observer.Observe('NextOnly_RefMadeBefore', O);
        Observer.Expect('NextOnly_RefMadeBefore', 'Live: 4 ; Nothing None: 3 4 5 ; Nothing GetFilters: 3 4 5 ; Nothing FindFirst: 3 4 5 ; Modify None: 3 4 5 ; Modify GetFilters: 3 4 5 ; Modify FindFirst: 3 4 5 ; GetFilters None: 3 4 5 ; SetRange None: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CountAndIsEmpty()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 1) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 1) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 1) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 1) + '; ';
        Observer.Observe('Read_CountAndIsEmpty', O);
        Observer.Expect('Read_CountAndIsEmpty', 'Live: 2 true; Setter: 5 false; Second: 5 false; SecondThenSetter: 5 false; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_FilterText()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 2) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 2) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 2) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 2) + '; ';
        Observer.Observe('Read_FilterText', O);
        Observer.Expect('Read_FilterText', 'Live: [Flag: Yes] [Yes] true [] false; Setter: [] [] false [] false; Second: [] [] false [] false; SecondThenSetter: [] [] false [] false; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_View()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 3) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 3) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 3) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 3) + '; ';
        Observer.Observe('Read_View', O);
        Observer.Expect('Read_View', 'Live: VERSION(1) SORTING(Field1) / VERSION(1) SORTING(Field1) WHERE(Field3=1(1)); Setter: VERSION(1) SORTING(Field1) / VERSION(1) SORTING(Field1); Second: VERSION(1) SORTING(Field1) / VERSION(1) SORTING(Field1); SecondThenSetter: VERSION(1) SORTING(Field1) / VERSION(1) SORTING(Field1); ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CalcSums()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 4) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 4) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 4) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 4) + '; ';
        Observer.Observe('Read_CalcSums', O);
        Observer.Expect('Read_CalcSums', 'Live: 6; Setter: 15; Second: 15; SecondThenSetter: 15; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CountWithGroup2()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 5) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 5) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 5) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 5) + '; ';
        Observer.Observe('Read_CountWithGroup2', O);
        Observer.Expect('Read_CountWithGroup2', 'Live: 2; Setter: 4; Second: 4; SecondThenSetter: 4; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_SetRangeOfTextInGroup1()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 6) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 6) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 6) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 6) + '; ';
        Observer.Observe('Read_SetRangeOfTextInGroup1', O);
        Observer.Expect('Read_SetRangeOfTextInGroup1', 'Live: [Flag: Yes, Txt: ''''] [Flag: Yes, Txt: ''''] 2 4 / 2 / 2; Setter: [Txt: ''''] [Txt: ''''] 1 2 3 4 5 / 5 / 5; Second: [Txt: ''''] [Txt: ''''] 1 2 3 4 5 / 5 / 5; SecondThenSetter: [Txt: ''''] [Txt: ''''] 1 2 3 4 5 / 5 / 5; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_ModifyAll()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 7) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 7) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 7) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 7) + '; ';
        Observer.Observe('Read_ModifyAll', O);
        Observer.Expect('Read_ModifyAll', 'Live: 2x 4x ; Setter: 1x 2x 3x 4x 5x ; Second: 1x 2x 3x 4x 5x ; SecondThenSetter: 1x 2x 3x 4x 5x ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_DeleteAll()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 8) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 8) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 8) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 8) + '; ';
        Observer.Observe('Read_DeleteAll', O);
        Observer.Expect('Read_DeleteAll', 'Live: left ; Setter: left ; Second: left ; SecondThenSetter: left ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CopyFilter()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 9) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 9) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 9) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 9) + '; ';
        Observer.Observe('Read_CopyFilter', O);
        Observer.Expect('Read_CopyFilter', 'Live: [Fl: Yes]; Setter: []; Second: []; SecondThenSetter: []; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CountInGroup1()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 10) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 10) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 10) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 10) + '; ';
        Observer.Observe('Read_CountInGroup1', O);
        Observer.Expect('Read_CountInGroup1', 'Live: 2; Setter: 5; Second: 5; SecondThenSetter: 5; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_FindSetInGroup1()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 11) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 11) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 11) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 11) + '; ';
        Observer.Observe('Read_FindSetInGroup1', O);
        Observer.Expect('Read_FindSetInGroup1', 'Live: 2 4 ; Setter: 1 2 3 4 5 ; Second: 1 2 3 4 5 ; SecondThenSetter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_SetView()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 12) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 12) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 12) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 12) + '; ';
        Observer.Observe('Read_SetView', O);
        Observer.Expect('Read_SetView', 'Live: 2 4 ; Setter: 1 2 3 4 5 ; Second: 1 2 3 4 5 ; SecondThenSetter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_CopyOfTheCopy()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 13) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 13) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 13) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 13) + '; ';
        Observer.Observe('Read_CopyOfTheCopy', O);
        Observer.Expect('Read_CopyOfTheCopy', 'Live: 2 4 / 2 4 ; Setter: 1 2 3 4 5 / 1 2 3 4 5 ; Second: 1 2 3 4 5 / 1 2 3 4 5 ; SecondThenSetter: 1 2 3 4 5 / 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('PageHandler')]
    procedure Group1_StaleLoop_Read_PageRunModal()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 14) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 14) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 14) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 14) + '; ';
        Observer.Observe('Read_PageRunModal', O);
        Observer.Expect('Read_PageRunModal', 'Live: 2 4 0 ; Setter: 1 2 3 4 5 0 ; Second: 1 2 3 4 5 0 ; SecondThenSetter: 1 2 3 4 5 0 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_ReportTableView()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 15) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 15) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 15) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 15) + '; ';
        Observer.Observe('Read_ReportTableView', O);
        Observer.Expect('Read_ReportTableView', 'Live: 2 4 ; Setter: 1 2 3 4 5 ; Second: 1 2 3 4 5 ; SecondThenSetter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_Reset()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Live: ' + Lib.ReadCell(4, 4, 16) + '; ';
        O += 'Setter: ' + Lib.ReadCell(1, 4, 16) + '; ';
        O += 'Second: ' + Lib.ReadCell(2, 4, 16) + '; ';
        O += 'SecondThenSetter: ' + Lib.ReadCell(3, 4, 16) + '; ';
        Observer.Observe('Read_Reset', O);
        Observer.Expect('Read_Reset', 'Live: 2 4 ; Setter: 1 2 3 4 5 ; Second: 1 2 3 4 5 ; SecondThenSetter: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_Read_ReportTableView_LiveAssign()
    var
        Lib: Codeunit "REC FG1 SL Lib";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'LiveAssign: ' + Lib.ReadCell(4, 1, 15) + '; ';
        Observer.Observe('Read_ReportTableView_LiveAssign', O);
        Observer.Expect('Read_ReportTableView_LiveAssign', 'LiveAssign: 2 4 ; ');
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure PageHandler(var P: TestPage "REC FG1 SL Page")
    var
        Log: Codeunit "REC FG1 SL Log";
    begin
        if P.First() then
            repeat
                Log.Add(P.Id.AsInteger());
            until not P.Next();
    end;
}

codeunit 63313 "REC FG1 SL Second Codeunit"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindSet()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(1, 1, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(2, 1, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(3, 1, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(4, 1, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(5, 1, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindSet', O);
        Observer.Expect('NextCodeunit_FindSet', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindSetTrue()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(6, 2, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(7, 2, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(8, 2, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(9, 2, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(10, 2, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindSetTrue', O);
        Observer.Expect('NextCodeunit_FindSetTrue', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindMinus()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(11, 3, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(12, 3, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(13, 3, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(14, 3, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(15, 3, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindMinus', O);
        Observer.Expect('NextCodeunit_FindMinus', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindPlus()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(16, 4, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(17, 4, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(18, 4, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(19, 4, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(20, 4, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindPlus', O);
        Observer.Expect('NextCodeunit_FindPlus', 'Copy Nothing None: 5 4 3 2 1 ; Copy Modify None: 5 4 3 2 1 ; SetTable Nothing None: 5 4 3 2 1 ; SetTable Modify None: 5 4 3 2 1 ; SetTable Modify GetFilters: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_NextTwo()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(21, 5, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(22, 5, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(23, 5, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(24, 5, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(25, 5, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_NextTwo', O);
        Observer.Expect('NextCodeunit_NextTwo', 'Copy Nothing None: 1 3 5 ; Copy Modify None: 1 3 5 ; SetTable Nothing None: 1 3 5 ; SetTable Modify None: 1 3 5 ; SetTable Modify GetFilters: 1 3 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindFirst()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(26, 6, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(27, 6, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(28, 6, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(29, 6, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(30, 6, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindFirst', O);
        Observer.Expect('NextCodeunit_FindFirst', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindLast()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(31, 7, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(32, 7, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(33, 7, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(34, 7, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(35, 7, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindLast', O);
        Observer.Expect('NextCodeunit_FindLast', 'Copy Nothing None: 5 4 3 2 1 ; Copy Modify None: 5 4 3 2 1 ; SetTable Nothing None: 5 4 3 2 1 ; SetTable Modify None: 5 4 3 2 1 ; SetTable Modify GetFilters: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_CurrentKey()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(36, 8, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(37, 8, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(38, 8, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(39, 8, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(40, 8, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_CurrentKey', O);
        Observer.Expect('NextCodeunit_CurrentKey', 'Copy Nothing None: 5 4 3 2 1 ; Copy Modify None: 5 4 3 2 1 ; SetTable Nothing None: 5 4 3 2 1 ; SetTable Modify None: 5 4 3 2 1 ; SetTable Modify GetFilters: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_Descending()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(41, 9, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(42, 9, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(43, 9, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(44, 9, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(45, 9, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_Descending', O);
        Observer.Expect('NextCodeunit_Descending', 'Copy Nothing None: 5 4 3 2 1 ; Copy Modify None: 5 4 3 2 1 ; SetTable Nothing None: 5 4 3 2 1 ; SetTable Modify None: 5 4 3 2 1 ; SetTable Modify GetFilters: 5 4 3 2 1 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_MarkedOnly()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(46, 10, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(47, 10, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(48, 10, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(49, 10, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(50, 10, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_MarkedOnly', O);
        Observer.Expect('NextCodeunit_MarkedOnly', 'Copy Nothing None: 1 2 3 ; Copy Modify None: 1 2 3 ; SetTable Nothing None: 1 2 3 ; SetTable Modify None: 1 2 3 ; SetTable Modify GetFilters: 1 2 3 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_Get()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(51, 11, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(52, 11, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(53, 11, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(54, 11, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(55, 11, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_Get', O);
        Observer.Expect('NextCodeunit_Get', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindEqual()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(56, 12, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(57, 12, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(58, 12, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(59, 12, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(60, 12, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindEqual', O);
        Observer.Expect('NextCodeunit_FindEqual', 'Copy Nothing None: 1 2 3 4 5 ; Copy Modify None: 1 2 3 4 5 ; SetTable Nothing None: 1 2 3 4 5 ; SetTable Modify None: 1 2 3 4 5 ; SetTable Modify GetFilters: 1 2 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_FindGreater()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(61, 13, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(62, 13, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(63, 13, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(64, 13, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(65, 13, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_FindGreater', O);
        Observer.Expect('NextCodeunit_FindGreater', 'Copy Nothing None: 3 4 5 ; Copy Modify None: 3 4 5 ; SetTable Nothing None: 3 4 5 ; SetTable Modify None: 3 4 5 ; SetTable Modify GetFilters: 3 4 5 ; ');
        Observer.Verify();
    end;

    [Test]
    procedure Group1_StaleLoop_NextCodeunit_NextOnly()
    var
        Holder: Codeunit "REC FG1 SL Holder";
        Observer: Codeunit "Probe Observer";
        O: Text;
    begin
        O += 'Copy Nothing None: ' + Holder.LoopHeld(66, 14, 1, 1) + '; ';
        O += 'Copy Modify None: ' + Holder.LoopHeld(67, 14, 2, 1) + '; ';
        O += 'SetTable Nothing None: ' + Holder.LoopHeld(68, 14, 1, 1) + '; ';
        O += 'SetTable Modify None: ' + Holder.LoopHeld(69, 14, 2, 1) + '; ';
        O += 'SetTable Modify GetFilters: ' + Holder.LoopHeld(70, 14, 2, 2) + '; ';
        Observer.Observe('NextCodeunit_NextOnly', O);
        Observer.Expect('NextCodeunit_NextOnly', 'Copy Nothing None: 3 4 5 ; Copy Modify None: 3 4 5 ; SetTable Nothing None: 3 4 5 ; SetTable Modify None: 3 4 5 ; SetTable Modify GetFilters: 3 4 5 ; ');
        Observer.Verify();
    end;
}
