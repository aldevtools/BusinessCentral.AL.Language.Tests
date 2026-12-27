// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: enums, tables and pages of EnumBlankCaptionOpenNew.al (75860, 75861)
// Probe: al-runner issue 7380 (follow-up). The blank Enum member on a line of a ListPart, over how the host Card is opened, the
//   stored headers, the lines under the linked key and the calls before the write.
// Area: cell name = opening (E OpenEdit, V OpenView, N OpenNew with key H1 typed), stored headers (Z none, B blank key, H key H1,
//   X key H2, two letters two headers, L the second header has a line of its own), enum members (3, 2), lines under the linked key,
//   calls (LN Last and Next, C none, L Last, X Next, W New, F First).
// Neighbours (not repeated here): EnumBlankOpenNewMatrix.al (stored head H1 or none, Last and Next).
// BC versions: 27, 28, 29 (corpus CI)

codeunit 75874 "EBN Enum Blank Header Tests"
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
    procedure EB_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_LN()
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
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_2_1_LN()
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
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_2_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=0 closed=heads=2 [] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=1 []/10000:1/1/L1 closed=heads=2 [] [H2] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_3_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=2 [] [H2] lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=0 closed=heads=2 [] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_2_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=1 []/10000:1/1/L1 closed=heads=2 [] [H2] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_2_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=2 [] [H2] lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=0 closed=heads=2 [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_1_LN()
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
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=0 closed=heads=2 [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_2_1_LN()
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
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_2_2_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBXL_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 1);
        SeedLines('H2', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=2 []/10000:1/1/L1 [H2]/10000:1/1/L1 closed=heads=2 [] [H2] lines=2 []/10000:1/1/L1 [H2]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBXL_2_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 1);
        SeedLines('H2', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H2] lines=2 []/10000:1/1/L1 [H2]/10000:1/1/L1 closed=heads=2 [] [H2] lines=2 []/10000:1/1/L1 [H2]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHXL_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        SeedLines('H2', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H2]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H2]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHXL_2_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedHead('H2');
        SeedLines('H1', 1);
        SeedLines('H2', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H2]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=2 [H1]/10000:1/1/L1 [H2]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EZ_3_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=0 lines=1 []/10000:1/1/L1 closed=heads=0 lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EHX_3_1_F()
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
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=2 [H1] [H2] lines=1 [H1]/10000:1/1/L1 closed=heads=2 [H1] [H2] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EBX_3_1_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=2 [] [H2] lines=1 []/10000:1/1/L1 closed=heads=2 [] [H2] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_2_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:0/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_2_F()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.First();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=1 [] lines=2 []/10000:0/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NX_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H2');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=0 closed=heads=2 [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NX_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H2');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [H1] [H2] lines=0 closed=heads=2 [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NB_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H1] lines=0 closed=heads=2 [] [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NB_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=2 [] [H1] lines=0 closed=heads=2 [] [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NBX_3_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=3 [] [H1] [H2] lines=0 closed=heads=3 [] [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure NBX_2_0_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedHead('H2');
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=3 [] [H1] [H2] lines=0 closed=heads=3 [] [H1] [H2] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VH_2_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/0/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VB_3_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure VB_2_1_LN()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenView();
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/0/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_0_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_0_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_0_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_0_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=0 closed=heads=1 [H1] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_1_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 1);
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_1_X()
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
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_1_W()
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
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=1 [H1]/10000:1/1/L1 closed=heads=1 [H1] lines=1 [H1]/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_0_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_0_L()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.Last();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_0_X()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.Next();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_0_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=0 closed=heads=1 [] lines=0',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_C()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_L()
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
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[L1| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:0/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_X()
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
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_1_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 1);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=1 []/10000:1/1/L1 closed=heads=1 [] lines=1 []/10000:1/1/L1',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EH_3_2_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('H1');
        SeedLines('H1', 2);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2 closed=heads=1 [H1] lines=2 [H1]/10000:1/1/L1 [H1]/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure EB_3_2_W()
    var
        Host: TestPage "EBN Head Card";
        Shown: Text;
        Mid: Text;
    begin
        Clear();
        SeedHead('');
        SeedLines('', 2);
        Host.OpenEdit();
        Host.Lines.New();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Shown := Host.Lines.DescrCtl.Value() + '|' + Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('shown=[| ] mid=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2 closed=heads=1 [] lines=2 []/10000:1/1/L1 []/20000:1/1/L2',
            'shown=[' + Shown + '] mid=' + Mid + ' closed=' + Observe());
    end;
}
