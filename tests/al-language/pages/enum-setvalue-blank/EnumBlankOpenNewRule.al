// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: enums, tables and pages of EnumBlankCaptionOpenNew.al (75860, 75861)
// Probe: al-runner issue 7380 (follow-up). The blank Enum member (caption ' ') typed on a line of a ListPart of a Card: which line the
//   write reaches. 62 tests from a measured matrix of 576 cells (opening, stored headers, members, lines, calls before the write), 10 of longer sequences.
// What BC did, one rule for all cells:
//   1. The header the Card stands on decides the lines of the part. A stored header (OpenEdit, OpenView, or OpenNew with a free key typed;
//      the new header is stored at the first step on the part, not when its key is typed): the lines under its key. No stored header
//      (OpenEdit or OpenView with none, or OpenNew with a key that is taken): no line, also when lines with that key are stored.
//   2. The part has a blank new line after its lines under OpenEdit and under OpenNew with a free key; none under OpenView and
//      none under OpenNew with a taken key. There New() raises DB:ClientInsertDenied.
//   3. The part starts on its first line, or on the new line when it has none. New() opens a new line directly below the current one.
//      First and Last go to a stored line, Next goes down but never leaves a new line, Previous goes to the line above.
//   4. The write on a stored line changes that line, stored at Close. On the new line it stores nothing (our explanation, not shown by
//      the tests: the line holds the blank member already). With no line at all it raises TestRowNotFound.
//   The number of enum members (3 or 2), the number of lines and further stored headers change nothing.
// Area: cell name = opening (E OpenEdit, V OpenView, N OpenNew with key H1 typed), stored headers (Z none, B blank key, H key H1, HX keys
//   H1 and H2), enum members (3, 2), lines under the linked key, calls (C none, F First, L Last, X Next, W New, LN Last and Next).
//   Three lines and the letters F L X W P (P Previous) = the calls in that order. _KeyRead = the database before and after a read of the part.
//   _Read = the database and the line are read before the write.
// Neighbours (not repeated here): EnumBlankOpenNewHeaders.al and EnumBlankOpenNewMatrix.al (other cells of the same matrix),
//   EnumBlankOpenNewKeys.al (OpenNew with a taken key after Last and Next).
// BC versions: 27, 28, 29 (corpus CI)

codeunit 75860 "EBN Enum Blank Rule Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedHead(HeadKey: Code[20])
    var
        Head: Record "EBN Head";
    begin
        Head.Init();
        Head."No." := HeadKey;
        Head.Insert();
    end;

    local procedure SeedLines(HeadKey: Code[20]; Lines: Integer)
    var
        Line: Record "EBN Line";
        I: Integer;
    begin
        for I := 1 to Lines do begin
            Line.Init();
            Line."Head No." := HeadKey;
            Line."Line No." := I * 10000;
            Line.Descr := 'L' + Format(I);
            Line.Action3 := Line.Action3::Replace;
            Line.Action2 := Line.Action2::Replace;
            Line.Insert();
        end;
    end;

    local procedure Clear()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
    end;

    local procedure Observe(): Text
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        T: TextBuilder;
    begin
        T.Append('heads=' + Format(Head.Count()));
        if Head.FindSet() then
            repeat
                T.Append(' [' + Head."No." + ']');
            until Head.Next() = 0;
        T.Append(' lines=' + Format(Line.Count()));
        if Line.FindSet() then
            repeat
                T.Append(' [' + Line."Head No." + ']/' + Format(Line."Line No.") + ':' + Format(Line.Action3, 0, 9) + '/' + Format(Line.Action2, 0, 9) + '/' + Line.Descr);
            until Line.Next() = 0;
        exit(T.ToText());
    end;

    local procedure Expect(Expected: Text; Actual: Text)
    begin
        if Expected <> Actual then
            Error('expected %1, got %2', Expected, Actual);
    end;

    [Test]
    procedure EZ_3_0_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=0 closed=heads=0 lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=1 []/10000:1/1/L1 closed=heads=0 lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_3_1_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=1 []/10000:1/1/L1 closed=heads=0 lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_3_1_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=1 []/10000:1/1/L1 closed=heads=0 lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_2_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=1 []/10000:1/1/L1 closed=heads=0 lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_2_2_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=0 lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_3_10_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 10);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=10 []/10000:1/1/L1 []/20000:1/1/L2 []/30000:1/1/L3 []/40000:1/1/L4 []/50000:1/1/L5 []/60000:1/1/L6 []/70000:1/1/L7 []/80000:1/1/L8 []/90000:1/1/L9 []/100000:1/1/L10 closed=heads=0 lines=10 []/10000:1/1/L1 []/20000:1/1/L2 []/30000:1/1/L3 []/40000:1/1/L4 []/50000:1/1/L5 []/60000:1/1/L6 []/70000:1/1/L7 []/80000:1/1/L8 []/90000:1/1/L9 []/100000:1/1/L10',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_0_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_2_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/0/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_2_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_2_1_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_2_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_2_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_2_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_10_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 10);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L10| ] mid=heads=1 [H1] lines=10 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3 [H1]/40000:1/1/L4 [H1]/50000:1/1/L5 [H1]/60000:1/1/L6 [H1]/70000:1/1/L7 [H1]/80000:1/1/L8 [H1]/90000:1/1/L9 [H1]/100000:1/1/L10 closed=heads=1 [H1] lines=10 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3 [H1]/40000:1/1/L4 [H1]/50000:1/1/L5 [H1]/60000:1/1/L6 [H1]/70000:1/1/L7 [H1]/80000:1/1/L8 [H1]/90000:1/1/L9 [H1]/100000:0/1/L10',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_1_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_10_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 10);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=10 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3 [H1]/40000:1/1/L4 [H1]/50000:1/1/L5 [H1]/60000:1/1/L6 [H1]/70000:1/1/L7 [H1]/80000:1/1/L8 [H1]/90000:1/1/L9 [H1]/100000:1/1/L10 closed=heads=2 [H1] [H2] lines=10 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3 [H1]/40000:1/1/L4 [H1]/50000:1/1/L5 [H1]/60000:1/1/L6 [H1]/70000:1/1/L7 [H1]/80000:1/1/L8 [H1]/90000:1/1/L9 [H1]/100000:1/1/L10',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_2_1_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/0/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_2_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_2_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VZ_3_0_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        Host.OpenView();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_3_1_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenView();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_2_1_F()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.First();
        asserterror Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_3_1_L()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.Last();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_3_1_W()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenView();
        asserterror Host.Lines.New();
        Expect('DB:ClientInsertDenied', GetLastErrorCode());
        Expect('New method failed because Insert is not allowed. Page = EBN Line Part, Id = 75860.', GetLastErrorText());
    end;

    [Test]
    procedure VH_3_0_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        Host.OpenView();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VH_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VH_3_0_W()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        Host.OpenView();
        asserterror Host.Lines.New();
        Expect('DB:ClientInsertDenied', GetLastErrorCode());
        Expect('New method failed because Insert is not allowed. Page = EBN Line Part, Id = 75860.', GetLastErrorText());
    end;

    [Test]
    procedure VH_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenView();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_2_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenView();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_2_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenView();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_2_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_2_W()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenView();
        asserterror Host.Lines.New();
        Expect('DB:ClientInsertDenied', GetLastErrorCode());
        Expect('New method failed because Insert is not allowed. Page = EBN Line Part, Id = 75860.', GetLastErrorText());
    end;

    [Test]
    procedure VHX_3_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        Host.OpenView();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VB_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VB_3_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_0_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_0_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_2_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.First();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/0/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_1_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_2_1_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.New();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_2_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('H1', 2);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L2| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NB_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=2 [] [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [] [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NB_3_1_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [] [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NB_3_1_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [] [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NH_3_0_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NH_3_0_W()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        asserterror Host.Lines.New();
        Expect('DB:ClientInsertDenied', GetLastErrorCode());
        Expect('New method failed because Insert is not allowed. Page = EBN Line Part, Id = 75860.', GetLastErrorText());
    end;

    [Test]
    procedure NH_3_1_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NH_2_1_F()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.First();
        asserterror Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NH_3_1_L()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NH_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NHX_3_1_C()
    var
        Host: TestPage "EBN Head Card";
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure NZ_3_0_C_Read()
    var
        Host: TestPage "EBN Head Card";
        Before: Text;
        AtCall: Text;
    begin
        Clear();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        AtCall := Observe();
        Before := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Expect('at the call heads=0 lines=0', 'at the call ' + AtCall);
        Expect('before=[| ]', 'before=[' + Before + ']');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('closed heads=1 [H1] lines=0', 'closed ' + Observe());
    end;

    [Test]
    procedure NZ_3_1_C_Read()
    var
        Host: TestPage "EBN Head Card";
        Before: Text;
        AtCall: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        AtCall := Observe();
        Before := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Expect('at the call heads=0 lines=1 [H1]/10000:1/1/L1', 'at the call ' + AtCall);
        Expect('before=[L1|Replace]', 'before=[' + Before + ']');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('closed heads=1 [H1] lines=1 [H1]/10000:0/1/L1', 'closed ' + Observe());
    end;

    [Test]
    procedure NZ_3_1_F_Read()
    var
        Host: TestPage "EBN Head Card";
        Before: Text;
        AtCall: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.First();
        AtCall := Observe();
        Before := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Expect('at the call heads=1 [H1] lines=1 [H1]/10000:1/1/L1', 'at the call ' + AtCall);
        Expect('before=[L1|Replace]', 'before=[' + Before + ']');
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('closed heads=1 [H1] lines=1 [H1]/10000:0/1/L1', 'closed ' + Observe());
    end;

    [Test]
    procedure NH_3_1_C_Read()
    var
        Host: TestPage "EBN Head Card";
        Before: Text;
        AtCall: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        AtCall := Observe();
        Before := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Expect('at the call heads=1 [H1] lines=1 [H1]/10000:1/1/L1', 'at the call ' + AtCall);
        Expect('before=[|]', 'before=[' + Before + ']');
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure VZ_3_1_C_Read()
    var
        Host: TestPage "EBN Head Card";
        Before: Text;
        AtCall: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenView();
        AtCall := Observe();
        Before := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Expect('at the call heads=0 lines=1 []/10000:1/1/L1', 'at the call ' + AtCall);
        Expect('before=[|]', 'before=[' + Before + ']');
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('TestRowNotFound', GetLastErrorCode());
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure EH_3_3_WP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L1] closed=heads=1 [H1] lines=3 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure EH_3_3_XWP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L2] closed=heads=1 [H1] lines=3 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure EH_3_3_LWP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L3] closed=heads=1 [H1] lines=3 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:0/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure EH_3_3_WPX()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Previous();
        Host.Lines.Next();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[] closed=heads=1 [H1] lines=3 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure EH_3_3_WXP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Next();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L1] closed=heads=1 [H1] lines=3 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure EH_3_3_WWP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 3);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[] closed=heads=1 [H1] lines=3 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_3_WP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedLines('H1', 3);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L1] closed=heads=1 [H1] lines=3 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_3_XWP()
    var
        Host: TestPage "EBN Head Card";
        Line: Text;
    begin
        Clear();
        SeedLines('H1', 3);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Next();
        Host.Lines.New();
        Host.Lines.Previous();
        Line := Host.Lines.DescrCtl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Host.Close();
        Expect('line=[L2] closed=heads=1 [H1] lines=3 [H1]/10000:1/1/L1 [H1]/20000:0/1/L2 [H1]/30000:1/1/L3',
            'line=[' + Line + '] closed=' + Observe());
    end;

    [Test]
    procedure NZ_3_1_KeyRead()
    var
        Host: TestPage "EBN Head Card";
        AtKey: Text;
        Line: Text;
    begin
        Clear();
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        AtKey := Observe();
        Line := Host.Lines.DescrCtl.Value();
        Expect('after the key heads=0 lines=1 [H1]/10000:1/1/L1', 'after the key ' + AtKey);
        Expect('after the read heads=1 [H1] lines=1 [H1]/10000:1/1/L1', 'after the read ' + Observe());
    end;

    [Test]
    procedure NH_3_1_KeyRead()
    var
        Host: TestPage "EBN Head Card";
        AtKey: Text;
        Line: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        AtKey := Observe();
        Line := Host.Lines.DescrCtl.Value();
        Expect('after the key heads=1 [H1] lines=1 [H1]/10000:1/1/L1', 'after the key ' + AtKey);
        Expect('after the read heads=1 [H1] lines=1 [H1]/10000:1/1/L1', 'after the read ' + Observe());
    end;
}
