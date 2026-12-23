// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: enums, tables and pages of EnumBlankCaptionOpenNew.al (75860, 75861), test codeunit 75870
// Probe: al-runner issue 7380 (follow-up). Which values typed before the enum input matter, on the ListPart of a Card opened with OpenNew.
// Area: the value typed into the host key (empty; the key of a head that is already stored), the value typed into Descr of the new-row
//   line (none, a text, an empty text), an enum with three and with two members (E3, E2), and the input: Value(Format(the blank member))
//   (V), SetValue(the blank member) (S) or none (N).
// Neighbours (not repeated here): EnumBlankCaptionOpenNew.al (key H1, Descr none or typed).
// What a BC 28.5 service tier did, both enums: with an empty key the head is stored with that key and a typed Descr stores the line.
//   With the key of a stored head, the first input on the part raises 'The row does not exist on the TestPage.'. An empty Descr typed
//   into the new-row line stores no line, with and without the enum input.
// BC versions: 27, 28, 29 (corpus CI)

codeunit 75870 "EBN Enum Blank Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Observe(): Text
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        T: TextBuilder;
    begin
        T.Append(' heads=' + Format(Head.Count()));
        if Head.FindSet() then
            repeat
                T.Append(' [' + Head."No." + ']/' + Head.Descr);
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
    procedure E3_BlankKey_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKey_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.SetValue(Enum::"EBN Action3"::Empty);
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKey_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyD_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyD_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.SetValue(Enum::"EBN Action3"::Empty);
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyD_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action3Ctl.Value();
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_DupKey_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        asserterror Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E3_DupKey_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        asserterror Host.Lines.Action3Ctl.SetValue(Enum::"EBN Action3"::Empty);
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E3_DupKey_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action3Ctl.Value();
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[] after=[] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_DupKeyD_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E3_DupKeyD_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E3_DupKeyD_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E3_BlankDescr_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankDescr_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.SetValue(Enum::"EBN Action3"::Empty);
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankDescr_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyBlankDescr_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.Value(Format(Enum::"EBN Action3"::Empty));
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyBlankDescr_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        Host.Lines.Action3Ctl.SetValue(Enum::"EBN Action3"::Empty);
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E3_BlankKeyBlankDescr_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action3Ctl.Value();
        After := Host.Lines.Action3Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKey_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKey_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.SetValue(Enum::"EBN Action2"::Empty);
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKey_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyD_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyD_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.SetValue(Enum::"EBN Action2"::Empty);
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyD_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('typed');
        Before := Host.Lines.Action2Ctl.Value();
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=1 []/10000:0/0/typed',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_DupKey_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        asserterror Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E2_DupKey_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        asserterror Host.Lines.Action2Ctl.SetValue(Enum::"EBN Action2"::Empty);
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E2_DupKey_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Before := Host.Lines.Action2Ctl.Value();
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[] after=[] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_DupKeyD_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E2_DupKeyD_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E2_DupKeyD_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Head."No." := 'H1';
        Head.Insert();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        asserterror Host.Lines.DescrCtl.SetValue('typed');
        Expect('The row does not exist on the TestPage.', GetLastErrorText());
    end;

    [Test]
    procedure E2_BlankDescr_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankDescr_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.SetValue(Enum::"EBN Action2"::Empty);
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankDescr_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('H1');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 [H1]/ lines=0 closed= heads=1 [H1]/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyBlankDescr_V()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.Value(Format(Enum::"EBN Action2"::Empty));
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyBlankDescr_S()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        Host.Lines.Action2Ctl.SetValue(Enum::"EBN Action2"::Empty);
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;

    [Test]
    procedure E2_BlankKeyBlankDescr_N()
    var
        Head: Record "EBN Head";
        Line: Record "EBN Line";
        Host: TestPage "EBN Head Card";
        Before: Text;
        Mid: Text;
        After: Text;
    begin
        Head.DeleteAll();
        Line.DeleteAll();
        Host.OpenNew();
        Host.NoCtl.SetValue('');
        Host.Lines.Last();
        Host.Lines.Next();
        Host.Lines.DescrCtl.SetValue('');
        Before := Host.Lines.Action2Ctl.Value();
        After := Host.Lines.Action2Ctl.Value();
        Mid := Observe();
        Host.Close();
        Expect('before=[ ] after=[ ] mid= heads=1 []/ lines=0 closed= heads=1 []/ lines=0',
            'before=[' + Before + '] after=[' + After + '] mid=' + Mid + ' closed=' + Observe());
    end;
}
